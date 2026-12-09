import 'package:campus_ping/core/errors/failure.dart';
import 'package:campus_ping/features/notices/domain/entities/notice.dart';
import 'package:campus_ping/features/notices/domain/repositories/notice_repository.dart';

Notice buildNotice({
  String id = 'n_001',
  String category = 'classes',
  bool isRead = false,
  String publishedAt = '09:45:00',
  String? attachmentUrl,
  String? titleEn,
  String? titleBn,
  String? bodyEn,
  String? bodyBn,
}) {
  return Notice(
    id: id,
    category: category,
    titleEn: titleEn ?? 'Class rescheduled',
    titleBn: titleBn ?? 'ক্লাসের সময় পরিবর্তন',
    bodyEn: bodyEn ?? "Tomorrow's Math class moves from 4 PM to 5 PM.",
    bodyBn: bodyBn ?? 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
    publishedAt: publishedAt,
    isRead: isRead,
    attachmentUrl: attachmentUrl,
  );
}

List<Notice> buildSampleNotices() {
  return <Notice>[
    buildNotice(id: 'n_001', category: 'classes', publishedAt: '09:45:00'),
    buildNotice(
      id: 'n_002',
      category: 'general',
      publishedAt: '11:59:59',
      isRead: true,
      titleEn: 'Holiday notice',
      titleBn: 'ছুটির বিজ্ঞপ্তি',
    ),
    buildNotice(
      id: 'n_003',
      category: 'exams',
      publishedAt: '16:00:01',
      titleEn: 'Exam reminder',
      titleBn: 'পরীক্ষার অনুস্মারক',
    ),
  ];
}

/// Configurable in-memory repository used by controller/widget tests.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository({
    List<Notice>? seed,
    this.failLoad = false,
    this.failBulk = false,
    this.saveDelay,
    this.bulkDelay,
    this.refreshDelay,
  }) : seed = seed ?? buildSampleNotices();

  List<Notice> seed;
  bool failLoad;
  bool failBulk;
  Duration? saveDelay;
  Duration? bulkDelay;
  Duration? refreshDelay;

  final Set<String> failSaveIds = <String>{};
  final Set<String> failUnreadSaveIds = <String>{};
  final List<String> savedIds = <String>[];
  final List<String> savedUnreadIds = <String>[];

  int loadCalls = 0;
  int refreshCalls = 0;
  int saveCalls = 0;
  int unreadCalls = 0;
  int bulkCalls = 0;

  @override
  Future<List<Notice>> getNotices() async {
    loadCalls++;
    if (failLoad) throw const Failure(FailureKind.load);
    return List<Notice>.of(seed);
  }

  @override
  Future<List<Notice>> refreshNotices() async {
    refreshCalls++;
    if (refreshDelay != null) await Future<void>.delayed(refreshDelay!);
    if (failLoad) throw const Failure(FailureKind.refresh);
    return List<Notice>.of(seed);
  }

  @override
  Future<void> markNoticeAsRead(String id) async {
    saveCalls++;
    savedIds.add(id);
    if (saveDelay != null) await Future<void>.delayed(saveDelay!);
    if (failSaveIds.contains(id)) {
      throw Failure(FailureKind.save, noticeId: id, targetRead: true);
    }
  }

  @override
  Future<void> markNoticeAsUnread(String id) async {
    unreadCalls++;
    savedUnreadIds.add(id);
    if (saveDelay != null) await Future<void>.delayed(saveDelay!);
    if (failUnreadSaveIds.contains(id) || failSaveIds.contains(id)) {
      throw Failure(FailureKind.save, noticeId: id, targetRead: false);
    }
  }

  @override
  Future<void> markAllAsRead(List<String> ids) async {
    bulkCalls++;
    if (bulkDelay != null) await Future<void>.delayed(bulkDelay!);
    if (failBulk) throw const Failure(FailureKind.bulkSave);
  }
}
