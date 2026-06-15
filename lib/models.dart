class Notice {
  final String id;
  final String title;
  final String summary;
  final String content;
  final String author;
  final String date;

  const Notice({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.author,
    required this.date,
  });
}

class RepairOrder {
  final String id;
  final String type;
  final String location;
  final String description;
  final String status;
  final String date;

  const RepairOrder({
    required this.id,
    required this.type,
    required this.location,
    required this.description,
    required this.status,
    required this.date,
  });
}

class Activity {
  final String id;
  final String title;
  final String time;
  final String location;
  final int currentCount;
  final int maxCount;
  final String status;
  final String category;
  final String description;

  const Activity({
    required this.id,
    required this.title,
    required this.time,
    required this.location,
    required this.currentCount,
    required this.maxCount,
    required this.status,
    required this.category,
    required this.description,
  });

  bool get isFull => currentCount >= maxCount;
}

class LostFoundItem {
  final String id;
  final String title;
  final String description;
  final String location;
  final String date;
  final String type;
  final String contact;
  final String status;

  const LostFoundItem({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.date,
    required this.type,
    required this.contact,
    required this.status,
  });
}

class WeatherInfo {
  final String condition;
  final int temperature;
  final String city;
  final String weekday;

  const WeatherInfo({
    required this.condition,
    required this.temperature,
    required this.city,
    required this.weekday,
  });
}

class UserProfile {
  final String nickname;
  final String studentId;
  final String phone;

  const UserProfile({
    required this.nickname,
    required this.studentId,
    required this.phone,
  });
}

class ServiceEntry {
  final String label;
  final String route;

  const ServiceEntry({
    required this.label,
    required this.route,
  });
}