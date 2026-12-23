import '../../config/material.dart';

import '../../config/app_colors.dart';

// Shared

class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.tone,
    this.prosNearby,
    this.apiId = '',
    this.visitFee = 0,
    this.description = '',
    this.available = true,
    this.directBooking = false,
    this.project = false,
  });

  /// The slug from the backend, e.g. 'plumbing'.
  final String id;
  final String name;
  final IconData icon;
  final Tone tone;

  /// Null when we do not know it (the backend has no count per category).
  final int? prosNearby;

  /// Backend uuid, sent as category_id when a job is created.
  final String apiId;
  final int visitFee;
  final String description;
  final bool available;

  /// Known fixed-price service (opens C-33 instead of the AI composer).
  final bool directBooking;

  /// Installation / multi-step work (opens the C-34 scope builder).
  final bool project;
}

class Professional {
  const Professional({
    required this.id,
    required this.name,
    required this.trade,
    required this.rating,
    required this.reviews,
    required this.jobs,
    required this.years,
    this.km,
    this.photo,
    this.vehicle = '',
    this.skills = const [],
    this.topRated = false,
    this.online = false,
    this.requestStatus,
  });

  final String id;
  final String name;
  final String trade;
  final double rating;

  /// New professionals have no reviews, 0.0 would look like a bad score.
  String get ratingText => rating == 0 ? 'New' : rating.toStringAsFixed(1);
  final int reviews;
  final int jobs;
  final double? km;
  final int years;
  final String? photo;
  final String vehicle;
  final List<String> skills;
  final bool topRated;
  final bool online;

  /// Status of a request already sent to this pro for the current job.
  final String? requestStatus;

  String get firstName => name.split(' ').first;

  String get distance => km == null ? 'Nearby' : '${km!.toStringAsFixed(1)} km';
}

/// A review other customers left, shown on the professional's profile.
class PublicReview {
  const PublicReview(this.name, this.stars, this.text, this.when);

  final String name;
  final int stars;
  final String text;
  final String when;
}

class QuoteLine {
  QuoteLine(this.label, this.amount);

  final String label;
  final int amount;
}

class ChatMessage {
  ChatMessage({required this.text, required this.mine, required this.time, this.image, this.id});

  final String text;
  final bool mine;
  final String time;
  final String? image;
  final String? id;
}

class AppNotice {
  AppNotice({
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.tone,
    this.unread = false,
    this.kind = 'system',
    this.route,
    this.id,
    this.jobId,
    this.ticketId,
  });

  /// Set when support answered a ticket.
  final String? ticketId;

  final String title;
  final String body;
  final String time;
  final IconData icon;
  final Tone tone;
  bool unread;

  /// Used by the Pro inbox filters: jobs, payments or system.
  final String kind;
  final String? route;
  final String? id;
  final String? jobId;
}

class SupportTicket {
  SupportTicket({
    required this.id,
    required this.category,
    required this.subject,
    required this.description,
    required this.created,
    this.status = 'In review',
    this.code,
  });

  final String id;
  final String category;
  final String subject;
  String description;
  final String created;
  String status;

  /// Readable number like TCK-123456, the id is the backend uuid.
  final String? code;

  String get number => code ?? id;
}

// Customer

enum JobStatus { requested, accepted, onTheWay, quoteReceived, inProgress, workDone, completed, cancelled }

class CustomerJob {
  CustomerJob({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.when,
    required this.status,
    this.code = '',
    this.apiStatus = '',
    this.proId,
    this.address = '',
    this.visitFee = 0,
    this.quote = const [],
    this.paid,
    this.payMethod,
    this.rating,
    this.completedOn,
  });

  final String id;
  String code;
  String title;
  final String categoryId;
  String when;
  JobStatus status;

  /// Status exactly as the backend sends it, e.g. BOOKED or DISPUTED.
  String apiStatus;
  String? proId;
  String address;
  int visitFee;
  List<QuoteLine> quote;
  int? paid;
  String? payMethod;
  double? rating;
  String? completedOn;

  // filled from GET /jobs/{id}
  String description = '';
  String? quoteId;
  int? quoteTotalFromApi;
  String? arrivalCode;

  /// True once GET /jobs/{id} filled this in, the list only has the basics.
  bool detailed = false;
  bool arrived = false;
  List<String> actions = [];
  double? proLat;
  double? proLng;
  String? paymentId;
  String? paymentStatus;
  int? paymentAmount;
  String? receiptNo;
  List<String> photos = [];
  String? completionNote;
  String? disputeCode;

  /// When each step happened, by event type (pro_accepted, pro_arrived ...).
  Map<String, DateTime> eventTimes = {};

  int get quoteTotal => quoteTotalFromApi ?? quote.fold(0, (sum, l) => sum + l.amount);

  bool get isActive => status != JobStatus.completed && status != JobStatus.cancelled;

  bool get isDisputed => apiStatus == 'DISPUTED';

  bool can(String action) => actions.contains(action);

  /// Line under the title on the job cards.
  String statusLine(String? proName) {
    if (isDisputed) return 'Dispute under review';
    switch (status) {
      case JobStatus.requested:
        return 'Awaiting acceptance';
      case JobStatus.accepted:
      case JobStatus.onTheWay:
        return '${proName ?? 'Professional'} · $when';
      case JobStatus.quoteReceived:
        return 'Quote received · Rs ${quoteTotal.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}';
      case JobStatus.inProgress:
        return 'Work in progress · ${proName ?? ''}';
      case JobStatus.workDone:
        return 'Marked complete · review the work';
      case JobStatus.completed:
        return 'Completed ${completedOn ?? ''}${rating != null ? ' · Rated ${rating!.toStringAsFixed(1)}' : ''}';
      case JobStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class Address {
  Address({
    required this.id,
    required this.label,
    required this.line,
    required this.area,
    this.isDefault = false,
    this.city = '',
    this.latitude,
    this.longitude,
  });

  final String id;
  String label;
  String line;
  String area;
  bool isDefault;
  String city;
  double? latitude;
  double? longitude;

  String get full => area.isEmpty || line.contains(area) ? line : '$line, $area';

  IconData get icon {
    switch (label.toLowerCase()) {
      case 'home':
        return Icons.home_outlined;
      case 'office':
        return Icons.work_outline_rounded;
      default:
        return Icons.favorite_border_rounded;
    }
  }

  Tone get tone {
    switch (label.toLowerCase()) {
      case 'home':
        return Tone.blue;
      case 'office':
        return Tone.teal;
      default:
        return Tone.red;
    }
  }
}

class PaymentRecord {
  PaymentRecord({
    required this.receiptNo,
    required this.jobId,
    required this.title,
    required this.date,
    required this.method,
    required this.amount,
    required this.proName,
    this.id = '',
    this.status = '',
  });

  final String receiptNo;
  final String jobId;
  final String title;
  final String date;
  final String method;
  final int amount;
  final String proName;
  final String id;
  final String status;

  bool get settled => status == 'CASH_CONFIRMED' || status == 'PAID';
}

/// Everything the customer fills in while reporting a problem (C-09 to C-15).
/// Follow-up question from the AI intake (C-12).
class AiQuestion {
  const AiQuestion(this.text, this.options);

  final String text;
  final List<String> options;

  static List<AiQuestion> listFrom(Object? items) => [
        for (final q in (items as List? ?? const []))
          AiQuestion('${q['text']}', [for (final o in q['options'] as List) '$o']),
      ];
}

class RequestDraft {
  String description = '';
  String language = 'English';
  final List<String> photos = [];
  final List<String> voiceNotes = [];
  String? video;
  final Map<String, String> answers = {};
  String note = '';

  /// Slug of the category the customer picked or confirmed, null until then.
  String? categoryId;
  String category = '';
  String issue = '';
  String severity = 'Normal';
  bool risky = false;

  /// What the AI said: its result id, the services it thinks fit (best first)
  /// and the questions for [questionsFor].
  String? aiResultId;
  List<String> aiGuesses = [];
  List<AiQuestion> questions = [];
  String? questionsFor;

  /// The backend safety check found gas, fire or shock words.
  bool emergency = false;
  String safetyMessage = '';
  bool urgent = false;
  String slot = 'Today, 4 PM';
  DateTime? slotTime;
  String? proId;

  /// Job created on the backend for this draft (the C-16 matches belong to it).
  String? jobId;

  /// What "Save as draft" keeps on the phone.
  Map<String, dynamic> toJson() => {
        'description': description,
        'language': language,
        'photos': photos,
        'voice': voiceNotes,
        'video': video,
        'answers': answers,
        'note': note,
        'category_id': categoryId,
        'category': category,
        'risky': risky,
        'emergency': emergency,
        'urgent': urgent,
        'ai_result': aiResultId,
        'slot': slot,
      };

  static RequestDraft fromJson(Map<String, dynamic> d) => RequestDraft()
    ..description = d['description'] as String
    ..language = d['language'] as String
    ..photos.addAll(List<String>.from(d['photos'] as List))
    ..voiceNotes.addAll(List<String>.from(d['voice'] as List))
    ..video = d['video'] as String?
    ..answers.addAll(Map<String, String>.from(d['answers'] as Map))
    ..note = d['note'] as String
    ..categoryId = d['category_id'] as String?
    ..category = d['category'] as String
    ..risky = d['risky'] as bool
    ..emergency = d['emergency'] as bool
    ..urgent = d['urgent'] as bool
    ..aiResultId = d['ai_result'] as String?
    ..slot = d['slot'] as String;
}

// Professional

class JobRequest {
  JobRequest({
    required this.id,
    required this.title,
    required this.area,
    required this.km,
    required this.minutesLeft,
    required this.payout,
    required this.category,
    required this.icon,
    required this.tone,
    this.urgent = false,
    this.time = 'Today, 4:00 PM',
    this.visitFee = 500,
    this.description = '',
  });

  final String id;
  final String title;
  final String area;
  final double km;
  int minutesLeft;
  final int payout;
  final String category;
  final IconData icon;
  final Tone tone;
  final bool urgent;
  final String time;
  final int visitFee;
  final String description;
}

enum ProJobStatus { active, upcoming, completed, cancelled }

class ProJob {
  ProJob({
    required this.id,
    required this.title,
    required this.area,
    required this.status,
    required this.when,
    this.amount = 0,
    this.icon = Icons.home_outlined,
    this.tone = Tone.blue,
    this.backendStatus = '',
    this.paymentId,
    this.paymentStatus,
  });

  final String id;
  final String title;
  final String area;
  ProJobStatus status;
  String when;
  int amount;
  final IconData icon;
  final Tone tone;

  /// Status string from the API, e.g. BOOKED or COMPLETED.
  final String backendStatus;
  final String? paymentId;
  final String? paymentStatus;
}

class EarningTxn {
  EarningTxn({
    required this.id,
    required this.jobTitle,
    required this.when,
    required this.method,
    required this.customerPaid,
    required this.fee,
    this.status = 'Settled',
    this.jobId = '',
    this.code = '',
  });

  final String id;
  final String jobId;
  final String code;
  final String jobTitle;
  final String when;
  final String method;
  final int customerPaid;
  final int fee;
  String status;

  int get earning => customerPaid - fee;
}

class ProReview {
  ProReview({required this.name, required this.stars, required this.text, this.reply, this.id = '', this.jobTitle = ''});

  final String id;
  final String jobTitle;

  final String name;
  final int stars;
  final String text;
  String? reply;
}

class ChatThread {
  ChatThread({required this.name, required this.last, required this.time, this.support = false, this.jobId});

  final String? jobId;

  final String name;
  final String last;
  final String time;
  final bool support;
}

class QuoteVersion {
  QuoteVersion({required this.version, required this.amount, required this.note, required this.status});

  final int version;
  final int amount;
  final String note;
  String status; // Sent, Approved, Revised, Declined
}

class TimeOff {
  TimeOff({required this.title, required this.dates});

  String title;
  String dates;
}

/// Stage of the professional's current job, P-12 to P-16.
enum ProStage { enRoute, arrived, quoteSent, working, completed }
