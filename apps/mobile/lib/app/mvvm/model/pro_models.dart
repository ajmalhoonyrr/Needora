// Small models only the Needora Pro side uses.

/// Extra data of a lead that the shared JobRequest model does not hold.
class LeadInfo {
  LeadInfo({required this.jobId, this.expiresAt, this.photos = const [], this.code = ''});

  final String jobId;
  final DateTime? expiresAt;
  final List<String> photos;
  final String code;

  int get secondsLeft {
    if (expiresAt == null) return 0;
    final left = expiresAt!.difference(DateTime.now()).inSeconds;
    return left < 0 ? 0 : left;
  }
}

/// One line of the quote the pro is building. kind is labour or parts.
class ProQuoteItem {
  ProQuoteItem(this.label, this.amount, {this.kind = 'labour'});

  final String label;
  final int amount;
  final String kind;

  Map<String, dynamic> toJson() => {'label': label, 'amount': amount, 'kind': kind};
}

/// Portfolio photo saved on the server.
class PortfolioPhoto {
  PortfolioPhoto(this.id, this.url);

  final String id;
  final String url;
}
