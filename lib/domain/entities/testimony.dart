class Testimony {
  final int id;
  final int churchId;
  final int? memberId;
  final String title;
  final String content;
  final String category;
  final bool isAnonymous;
  final String status;
  final int encouragementsCount;
  final bool hasEncouraged;
  final bool isOwner;
  final String? authorName;

  /// Church of the testimony; only sent when the wall shows every church.
  final String? churchName;

  const Testimony({
    required this.id,
    required this.churchId,
    this.memberId,
    required this.title,
    required this.content,
    this.category = 'other',
    this.isAnonymous = false,
    this.status = 'approved',
    this.encouragementsCount = 0,
    this.hasEncouraged = false,
    this.isOwner = false,
    this.authorName,
    this.churchName,
  });
}

class CreateTestimonyParams {
  final int memberId;
  final String title;
  final String content;
  final String category;
  final bool isAnonymous;

  const CreateTestimonyParams({
    required this.memberId,
    required this.title,
    required this.content,
    this.category = 'other',
    this.isAnonymous = false,
  });
}
