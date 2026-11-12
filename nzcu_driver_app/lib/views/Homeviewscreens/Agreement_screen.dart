import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:nzcu_driver/core/network/dio_client.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class AgreementScreen extends StatefulWidget {
  const AgreementScreen({super.key});

  @override
  State<AgreementScreen> createState() => _AgreementScreenState();
}

class _AgreementScreenState extends State<AgreementScreen> {
  static const String _storageBaseUrl =
      'https://sgp1.digitaloceanspaces.com/satyakabir-bucket/';

  String? _agreementUrl;
  String? _localFilePath;
  String? _errorMessage;

  bool _isLoading = true;
  bool _downloading = false;

  SystemUiOverlayStyle? _originalStyle;

  @override
  void initState() {
    super.initState();

    _originalStyle = SystemChrome.latestStyle;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    _fetchCompanyData();
  }

  @override
  void dispose() {
    if (_originalStyle != null) {
      SystemChrome.setSystemUIOverlayStyle(_originalStyle!);
    }

    super.dispose();
  }

  // Safely update widget state after asynchronous operations.
  void _updateState(VoidCallback callback) {
    if (!mounted) return;

    setState(callback);
  }

  // Fetch company agreement information from API.
  Future<void> _fetchCompanyData() async {
    AppLogger.d('Fetching company agreement data...');

    _updateState(() {
      _isLoading = true;
      _errorMessage = null;
      _agreementUrl = null;
      _localFilePath = null;
    });

    try {
      final apiUrl = '${ApiPath.baseUri}/company/getCompany';

      final response = await DioClient.instance.get(apiUrl);

      if (response.statusCode != 200) {
        throw Exception('HTTP Error: ${response.statusCode}');
      }

      final dynamic responseData = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;

      if (responseData is! Map) {
        throw Exception('Invalid API response format');
      }

      final Map<String, dynamic> data = Map<String, dynamic>.from(responseData);

      if (data['success'] != true) {
        throw Exception(
          data['message']?.toString() ?? 'Failed to fetch agreement',
        );
      }

      final dynamic companyData = data['data'];

      if (companyData is! Map) {
        throw Exception('Company information not found');
      }

      final agreementPath = companyData['agreement']?.toString().trim() ?? '';

      if (agreementPath.isEmpty) {
        _updateState(() {
          _errorMessage = 'No agreement available';
          _isLoading = false;
        });
        return;
      }

      final fullUrl = '$_storageBaseUrl$agreementPath';

      AppLogger.d('Agreement URL: $fullUrl');

      _updateState(() {
        _agreementUrl = fullUrl;
      });

      await _downloadPdfForViewing();
    } catch (error) {
      AppLogger.d('Agreement API Error: $error');

      _updateState(() {
        _errorMessage = 'Unable to fetch agreement. Please try again.';
        _isLoading = false;
      });
    }
  }

  // Download PDF into temporary directory for in-app viewing.
  Future<void> _downloadPdfForViewing() async {
    final agreementUrl = _agreementUrl;

    if (agreementUrl == null || agreementUrl.isEmpty) {
      _updateState(() {
        _errorMessage = 'Agreement URL not found';
        _isLoading = false;
      });
      return;
    }

    try {
      AppLogger.d('Downloading agreement PDF for viewing...');

      final response = await Dio().get<List<int>>(
        agreementUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode != 200 || response.data == null) {
        throw Exception('Failed to download PDF');
      }

      final directory = await getTemporaryDirectory();

      final file = File('${directory.path}/agreement_temp.pdf');

      await file.writeAsBytes(response.data!, flush: true);

      AppLogger.d('Agreement PDF saved: ${file.path}');

      _updateState(() {
        _localFilePath = file.path;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      AppLogger.d('PDF Preview Download Error: $error');

      _updateState(() {
        _errorMessage = 'Failed to load agreement PDF. Please try again.';
        _isLoading = false;
      });
    }
  }

  // Request storage permission on Android.
  Future<bool> _requestStoragePermission() async {
    if (!Platform.isAndroid) {
      return true;
    }

    try {
      var status = await Permission.storage.status;

      if (status.isGranted) {
        return true;
      }

      status = await Permission.storage.request();

      if (status.isGranted) {
        return true;
      }

      // Android 10+ uses scoped storage.
      // Allow the download attempt because modern Android versions
      // may not require this permission for app-specific storage.
      return true;
    } catch (error) {
      AppLogger.d('Storage Permission Error: $error');

      // Continue with the download attempt.
      return true;
    }
  }

  // Generate a safe PDF filename from the agreement URL.
  String _getPdfFileName(String agreementUrl) {
    try {
      final uri = Uri.parse(agreementUrl);

      if (uri.pathSegments.isNotEmpty) {
        final fileName = uri.pathSegments.last;

        if (fileName.toLowerCase().endsWith('.pdf')) {
          return fileName.replaceAll(RegExp(r'[^\w.-]'), '_');
        }
      }
    } catch (error) {
      AppLogger.d('Filename Parsing Error: $error');
    }

    return 'Agreement.pdf';
  }

  // Find a unique filename if the file already exists.
  Future<String> _getUniqueFilePath(
    String directoryPath,
    String fileName,
  ) async {
    String filePath = '$directoryPath/$fileName';

    if (!await File(filePath).exists()) {
      return filePath;
    }

    final nameWithoutExtension = fileName.replaceFirst(
      RegExp(r'\.pdf$', caseSensitive: false),
      '',
    );

    int counter = 1;

    while (await File(filePath).exists()) {
      filePath = '$directoryPath/${nameWithoutExtension}_$counter.pdf';
      counter++;
    }

    return filePath;
  }

  // Download agreement PDF to the device.
  Future<void> _downloadPdfToDevice() async {
    final agreementUrl = _agreementUrl;

    if (agreementUrl == null || agreementUrl.isEmpty || _downloading) {
      return;
    }

    final hasPermission = await _requestStoragePermission();

    if (!hasPermission) {
      CustomToast.showWarning('Storage permission required');
      return;
    }

    _updateState(() {
      _downloading = true;
    });

    try {
      AppLogger.d('Downloading agreement PDF to device...');

      final response = await Dio().get<List<int>>(
        agreementUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode != 200 || response.data == null) {
        throw Exception('Failed to download PDF');
      }

      final bytes = response.data!;

      Directory? downloadDirectory;

      if (Platform.isAndroid) {
        try {
          downloadDirectory = Directory('/storage/emulated/0/Download');

          if (!await downloadDirectory.exists()) {
            await downloadDirectory.create(recursive: true);
          }

          // Verify that the directory is writable.
          final testFile = File('${downloadDirectory.path}/.agreement_test');

          await testFile.writeAsString('test');
          await testFile.delete();
        } catch (error) {
          AppLogger.d('Public Downloads Folder Error: $error');

          downloadDirectory = await getExternalStorageDirectory();
        }
      } else {
        downloadDirectory = await getApplicationDocumentsDirectory();
      }

      if (downloadDirectory == null) {
        throw Exception('Download directory not available');
      }

      if (!await downloadDirectory.exists()) {
        await downloadDirectory.create(recursive: true);
      }

      final fileName = _getPdfFileName(agreementUrl);

      final filePath = await _getUniqueFilePath(
        downloadDirectory.path,
        fileName,
      );

      final file = File(filePath);

      await file.writeAsBytes(bytes, flush: true);

      AppLogger.d('Agreement PDF downloaded: $filePath');

      if (!mounted) return;

      CustomToast.showSuccess('PDF downloaded successfully!');

      // Open the downloaded PDF file.
      try {
        final result = await OpenFile.open(filePath);

        AppLogger.d('Open File Result: ${result.type} - ${result.message}');

        if (result.type != ResultType.done && mounted) {
          CustomToast.showWarning('PDF saved. Please check your file manager.');
        }
      } catch (error) {
        AppLogger.d('Open PDF Error: $error');

        if (mounted) {
          CustomToast.showWarning('PDF saved. Please check your file manager.');
        }
      }
    } catch (error) {
      AppLogger.d('PDF Download Error: $error');

      if (mounted) {
        CustomToast.showError(
          'Download failed. Please check your storage and internet connection.',
        );
      }
    } finally {
      _updateState(() {
        _downloading = false;
      });
    }
  }

  // Build screen app bar.
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Driver Agreement',
        style: TextStyle(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      elevation: 1,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      iconTheme: const IconThemeData(color: Colors.black),
      actions: [
        if (_agreementUrl != null && !_isLoading && _errorMessage == null)
          _downloading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.blue,
                      strokeWidth: 2,
                    ),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.download, color: Colors.blue),
                  tooltip: 'Download PDF',
                  onPressed: _downloadPdfToDevice,
                ),
      ],
    );
  }

  // Build loading screen.
  Widget _buildLoadingScreen() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.blue),
          SizedBox(height: 20),
          Text('Loading agreement...', style: TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }

  // Build error screen.
  Widget _buildErrorScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 20),
            Text(
              _errorMessage ?? 'Something went wrong',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchCompanyData,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // Build PDF viewer.
  Widget _buildPdfViewer() {
    final filePath = _localFilePath;

    if (filePath == null) {
      return _buildErrorScreen();
    }

    return PDFView(
      filePath: filePath,
      enableSwipe: true,
      swipeHorizontal: false,
      autoSpacing: true,
      pageFling: true,
      onRender: (pages) {
        AppLogger.d('PDF Pages: $pages');
      },
      onError: (error) {
        AppLogger.d('PDF Viewer Error: $error');

        _updateState(() {
          _errorMessage = 'Failed to load PDF';
        });
      },
      onPageError: (page, error) {
        AppLogger.d('PDF Page $page Error: $error');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: _isLoading
          ? _buildLoadingScreen()
          : _errorMessage != null
          ? _buildErrorScreen()
          : _buildPdfViewer(),
    );
  }
}
