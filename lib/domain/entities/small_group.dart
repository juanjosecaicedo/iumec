class SmallGroupMemberItem {
  final int id;
  final int memberId;
  final String fullName;
  final String role;
  final String status;

  const SmallGroupMemberItem({
    required this.id,
    required this.memberId,
    required this.fullName,
    required this.role,
    required this.status,
  });

  bool get isPending => status == 'pending';
  bool get isActive => status == 'active';
}

class SmallGroupSessionItem {
  final int id;
  final String date;
  final String topic;
  final String? notes;
  final int visitorsCount;

  const SmallGroupSessionItem({
    required this.id,
    required this.date,
    required this.topic,
    this.notes,
    this.visitorsCount = 0,
  });
}

class SmallGroup {
  final int id;
  final int churchId;
  final String name;
  final String? description;
  final String? category;
  final String? meetingDay;
  final String? meetingTime;
  final String? address;
  final int? capacity;
  final bool isOpen;
  final String status;
  final int membersCount;
  final String? myMembershipStatus;
  final String? myRole;
  final bool isLeader;
  final String? leaderName;
  final List<SmallGroupMemberItem> members;
  final List<SmallGroupSessionItem> recentSessions;

  const SmallGroup({
    required this.id,
    required this.churchId,
    required this.name,
    this.description,
    this.category,
    this.meetingDay,
    this.meetingTime,
    this.address,
    this.capacity,
    this.isOpen = true,
    this.status = 'active',
    this.membersCount = 0,
    this.myMembershipStatus,
    this.myRole,
    this.isLeader = false,
    this.leaderName,
    this.members = const [],
    this.recentSessions = const [],
  });

  bool get isMemberActive => myMembershipStatus == 'active';
  bool get isMemberPending => myMembershipStatus == 'pending';
}

class SmallGroupPage {
  final List<SmallGroup> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const SmallGroupPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}

class RecordSmallGroupSessionParams {
  final int smallGroupId;
  final int memberId;
  final String date;
  final String topic;
  final String? notes;
  final int visitorsCount;
  final List<Map<String, dynamic>> attendances;

  const RecordSmallGroupSessionParams({
    required this.smallGroupId,
    required this.memberId,
    required this.date,
    required this.topic,
    this.notes,
    this.visitorsCount = 0,
    this.attendances = const [],
  });
}
