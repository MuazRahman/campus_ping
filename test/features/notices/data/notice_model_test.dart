import 'package:campus_ping/features/notices/data/models/notice_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the brief snake_case JSON shape', () {
    final model = NoticeModel.fromJson(<String, dynamic>{
      'id': 'n_001',
      'category': 'classes',
      'title_en': 'Class rescheduled',
      'title_bn': 'ক্লাসের সময় পরিবর্তন',
      'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
      'body_bn': 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
      'published_at': '09:45:00',
      'is_read': false,
      'attachment_url': 'https://school.example.com/notice',
    });

    expect(model.id, 'n_001');
    expect(model.titleEn, 'Class rescheduled');
    expect(model.titleBn, contains('ক্লাস'));
    expect(model.publishedAt, '09:45:00');
    expect(model.isRead, isFalse);
    expect(model.attachmentUrl, 'https://school.example.com/notice');
  });

  test('defaults is_read to false and attachment to null', () {
    final model = NoticeModel.fromJson(<String, dynamic>{
      'id': 'n_002',
      'category': 'general',
      'title_en': 'Holiday',
      'title_bn': 'ছুটি',
      'body_en': 'Body',
      'body_bn': 'বডি',
      'published_at': '11:00:00',
    });

    expect(model.isRead, isFalse);
    expect(model.attachmentUrl, isNull);
  });

  test('maps to a domain entity with authoritative read flag', () {
    final model = NoticeModel.fromJson(<String, dynamic>{
      'id': 'n_003',
      'category': 'exams',
      'title_en': 'Exam',
      'title_bn': 'পরীক্ষা',
      'body_en': 'Body',
      'body_bn': 'বডি',
      'published_at': '16:00:01',
      'is_read': false,
    });

    final entity = model.toEntity(isRead: true);
    expect(entity.isRead, isTrue);
    expect(entity.isUnread, isFalse);
    expect(entity.titleFor('bn'), 'পরীক্ষা');
    expect(entity.bodyFor('en'), 'Body');
  });
}
