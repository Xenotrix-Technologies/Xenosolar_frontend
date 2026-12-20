class CompanyBranding {
  final String logo;
  final String title;
  final String notificationTopic;
  final int enquiryForMandatory;
  final int enquirySourceMandatory;
  final int consumerNameMandatory;
  final int consumerContactNoMandatory;
  final int leadInSales;
  final int quotationItemValue;
  final int additionalExpense;

  const CompanyBranding({
    this.logo = '',
    this.title = '',
    this.notificationTopic = '',
    this.enquiryForMandatory = 0,
    this.enquirySourceMandatory = 0,
    this.consumerNameMandatory = 0,
    this.consumerContactNoMandatory = 0,
    this.leadInSales = 0,
    this.quotationItemValue = 0,
    this.additionalExpense = 0,
  });

  CompanyBranding copyWith({
    String? logo,
    String? title,
    String? notificationTopic,
    int? enquiryForMandatory,
    int? enquirySourceMandatory,
    int? consumerNameMandatory,
    int? consumerContactNoMandatory,
    int? leadInSales,
    int? quotationItemValue,
    int? additionalExpense,
  }) {
    return CompanyBranding(
      logo: logo ?? this.logo,
      title: title ?? this.title,
      notificationTopic: notificationTopic ?? this.notificationTopic,
      enquiryForMandatory: enquiryForMandatory ?? this.enquiryForMandatory,
      enquirySourceMandatory:
          enquirySourceMandatory ?? this.enquirySourceMandatory,
      consumerNameMandatory:
          consumerNameMandatory ?? this.consumerNameMandatory,
      consumerContactNoMandatory:
          consumerContactNoMandatory ?? this.consumerContactNoMandatory,
      leadInSales: leadInSales ?? this.leadInSales,
      quotationItemValue: quotationItemValue ?? this.quotationItemValue,
      additionalExpense: additionalExpense ?? this.additionalExpense,
    );
  }
}
