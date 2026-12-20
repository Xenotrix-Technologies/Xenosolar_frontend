class ApiConfig {
  static const bool isCompanyCode = false;

  static String baseUrl = 'https://vh67mfcz-3512.inc1.devtunnels.ms/';

  static const String imgBaseUrl =
      'https://pub-b2e3330da2344ea490c08dd119392728.r2.dev/';

  static const String getCompanyUrl =
      'https://solarisapi.ufstech.net.in/settings/Get_Company_Url';

  static const String searchLeadDashboard = 'lead/Search_lead_Dashboard';
  static const String getStatusById = 'status/Get_Status_By_Id';
  static const String getTransferStatusById =
      'status/Get_Transfer_Status_By_Id';
  static const String getQuatationByCustomer =
      'quotation_master/Get_Quotation_By_Customer';
  static const String saveQuotationMaster =
      'quotation_master/Save_quotation_master';
  static const String getQuotationByMasterId =
      'quotation_master/Get_quotation_master';
  static const String deleteQuotation =
      'quotation_master/Delete_quotation_master';
  static const String getQuotationTypes =
      'quotation_master/get_quotation_types';
  static const String getCustomFieldQuotation =
      'quotation_details/get_custom_field_for_quotation';
  static const String getQuotationFields =
      'quotation_master/Get_Quotation_Fields';
  static const String getQuotationMasterPdf =
      'quotation_master/Get_quotation_master_pdf';
  static const String saveStructureMaterials =
      'quotation_details/Save_structure_materials';
  static const String getProfit = 'quotation_master/Get_Profit';
  static const String getItemMaterials = 'item/get_item_details';
  static const String getPdfAnnexure1 = 'lead/get_pdf_annexure1/';
  static const String getPdfAnnexure2 = 'lead/get_pdf_annexure2/';
  static const String getPdfAnnexure3 = 'lead/get_pdf_annexure3/';
  static const String getPdfNetMeterAgreement =
      'lead/get_pdf_net_meter_agreement/';
  static const String getPdfMnreAgreement = 'lead/get_pdf_mnre_agreement/';
  static const String getPdfLoanAgreement = 'lead/get_pdf_loan_agreement/';
  static const String getPdfSchedule = 'lead/get_pdf_schedule/';
  static const String getPdfCompletionReport =
      'lead/get_pdf_completion_report/';
  static const String getPdfKsebNetMeter = 'lead/get_pdf_kseb_net_meter/';
  static const String getPdfVendorAgreement = 'lead/get_pdf_vendor_agreement/';
  static const String getPdfWarranty = 'lead/get_pdf_warranty/';

  static void updateBaseUrl(String url) {
    if (isCompanyCode) {
      if (!url.endsWith('/')) {
        baseUrl = '$url/';
      } else {
        baseUrl = url;
      }
    }
  }
}
