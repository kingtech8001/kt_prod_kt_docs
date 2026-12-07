import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppConstants {
  AppConstants._();
  static const int historyPageSize = 25;
  static const double detailSkeletonHeaderHeight = 80;
  static const double detailSkeletonFieldHeight = 56;
  static const double detailSkeletonNotesHeight = 120;
  static const int detailSkeletonFieldCount = 8;

  // App Metadata
  static const String appName = 'DocHolder';
  static const String appTagline = 'King Technology Document Holder & Vault';
  static final RxString _appVersion = '1.0.12'.obs;
  static String get appVersion => _appVersion.value;
  static set appVersion(String value) => _appVersion.value = value;

  /// Loads dynamic app version from pubspec.yaml via PackageInfo
  static Future<void> loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.isNotEmpty) {
        appVersion = info.version;
      }
    } catch (e) {
      debugPrint('Failed to load package version: $e');
    }
  }

  // Supabase Configuration
  static const String supabaseUrl = 'https://db.docholder.kingtechnology.in';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoiYW5vbiIsImlzcyI6InN1cGFiYXNlIiwiaWF0IjoxNjA5NDU5MjAwLCJleHAiOjMzMjYwOTc2MDAwfQ.OBb1rjgP0-MKYhcpGdS0ahbyZaDR_B9jTQPI6nXLKhg';
  static const String storageBucket = 'documents';
  static const String webBaseUrl = 'https://kt-vault.kingtechnology.com';

  // King Technology Media Engine API Configuration
  static const String apiEngineBaseUrl = 'https://apiengine.kingtechnology.in';
  static const String apiEngineImageCompressEndpoint = '/api/image/compress';
  static const String apiEnginePdfCompressEndpoint = '/api/pdf/compress';

  // Supported Major Cities for Filtering
  static const List<String> supportedCities = [
    'All Cities',
    'Ahmedabad',
    'Surat',
    'Vadodara',
    'Rajkot',
    'Gandhinagar',
    'Bhavnagar',
    'Jamnagar',
    'Mumbai',
    'Pune',
    'Delhi NCR',
    'Bengaluru',
    'Hyderabad',
  ];

  // Utility Bill Subcategories
  static const List<String> utilitySubcategories = [
    'Light / Electricity Bill',
    'Gas Bill (PNG / Piped)',
    'Gas Cylinder (LPG)',
    'Water & Drainage Bill',
    'Internet / Broadband Bill',
    'Property Tax / House Tax',
    'Rent / Lease Receipt',
    'Landline / Phone Bill',
  ];

  // Appliance & Asset Subcategories
  static const List<String> applianceSubcategories = [
    'Fan Bill',
    'Washing Machine Bill',
    'Geyser / Water Heater Bill',
    'Air Conditioner (AC) Bill',
    'Refrigerator Bill',
    'Television (TV) Bill',
    'Microwave / Kitchen Appliance',
    'Laptop / Computer Bill',
    'Printer / Office Equipment',
    'CCTV / Security System',
    'Furniture / Fixture',
  ];

  // Popular Appliance Brands
  static const List<String> popularBrands = [
    'Samsung',
    'LG',
    'Havells',
    'Bajaj',
    'Crompton',
    'Daikin',
    'Voltas',
    'Blue Star',
    'Whirlpool',
    'IFB',
    'AO Smith',
    'Racold',
    'Orient',
    'Usha',
    'Dell',
    'HP',
    'Apple',
    'Lenovo',
    'Sony',
    'Philips',
    'Other',
  ];

  // Popular Vehicle & General Insurance Providers
  static const List<String> popularInsuranceProviders = [
    'HDFC ERGO General Insurance',
    'ICICI Lombard General Insurance',
    'Bajaj Allianz General Insurance',
    'Tata AIG General Insurance',
    'New India Assurance',
    'United India Insurance',
    'National Insurance Company',
    'Oriental Insurance Company',
    'Go Digit General Insurance',
    'Acko General Insurance',
    'SBI General Insurance',
    'Reliance General Insurance',
    'Royal Sundaram General Insurance',
    'Other Provider',
  ];

  // Popular Health Insurance & Mediclaim Providers
  static const List<String> popularHealthInsuranceProviders = [
    'Star Health and Allied Insurance',
    'Care Health Insurance (Religare)',
    'HDFC ERGO Health Insurance',
    'Niva Bupa Health Insurance (Max Bupa)',
    'ICICI Lombard Health Insurance',
    'Aditya Birla Health Insurance',
    'Bajaj Allianz Health Insurance',
    'Tata AIG Health Insurance',
    'ManipalCigna Health Insurance',
    'New India Assurance Mediclaim',
    'National Insurance Mediclaim',
    'Oriental Insurance Mediclaim',
    'United India Insurance Mediclaim',
    'Reliance Health Insurance',
    'SBI General Health Insurance',
    'Other Insurer',
  ];

  // Vehicle Pass Types (Annual / Monthly / Parking)
  static const List<String> vehiclePassTypes = [
    'Annual Toll Pass',
    'Monthly Toll Pass',
    'Annual Parking Pass',
    'Society / Campus Parking Permit',
    'Expressway / Highway Pass',
    'Commercial / Municipal Entry Pass',
    'Other Pass',
  ];

  // Vehicle Service Maintenance Types
  static const List<String> vehicleServiceTypes = [
    'Engine Oil Change',
    'Oil Filter Replacement',
    'Periodic / General Service',
    'Air Filter Replacement',
    'Cabin / AC Filter',
    'Brake Pads & Disc Service',
    'Tyre Rotation & Balancing',
    'Wheel Alignment',
    'Battery Health Check / Replace',
    'Coolant Flush / Top-Up',
    'Brake Fluid Service',
    'Transmission / Gearbox Oil',
    'Spark Plugs Replacement',
    'Wiper Blades Replacement',
    'AC Gas & Cooling Service',
    'Suspension & Shock Absorber',
    'Washing & Detailing',
    'Other Repairs',
  ];

  // Document Categories
  static const String catUtilityBills = 'utility_bills';
  static const String catApplianceWarranty = 'appliance_warranty';
  static const String catLegalDocs = 'legal_docs';
  static const String catFinancial = 'financial';
  static const String catIdentityDocs = 'identity_docs';
  static const String catVehicleDocs = 'vehicle_docs';

  static const String demoModeLabel = 'DEMO MODE (STATIC)';

  // Responsive Breakpoints (AI Master Context: Desktop > 1024px, Tablet 768-1024px, Mobile < 768px)
  static const double desktopBreakpoint = 1024.0;
  static const double tabletBreakpoint = 768.0;

  // Snackbar Sizing & Tokens
  static const double compactSnackbarMaxWidth = 400.0;
  static const double mobileSnackbarMargin = 16.0;

  // Layout Spacing & Geometry Tokens
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 20.0;
  static const double paddingExtraLarge = 24.0;
  static const double dialogHorizontalInset = 40.0;
  static const double filterControlMaxWidth = 240.0;
  static const double minInlineFieldWidth = 480.0;
  static const double personalDocumentCardHeight = 320.0;
  static const double vehicleDocumentCardHeight = 360.0;
  static const double paddingHero = 32.0;

  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;

  // Max Upload File Size: 50 MB
  static const int maxFileSize = 50 * 1024 * 1024;
}
