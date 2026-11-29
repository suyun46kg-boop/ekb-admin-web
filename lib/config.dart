const String kSupabaseUrl = 'https://ekbkyrgyz.site';
const String kSupabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoiYW5vbiIsImlzcyI6InN1cGFiYXNlIiwiaWF0IjoxNzg0NjMzOTU2LCJleHAiOjE5NDIzMTM5NTZ9.rYqfuiB6GTNYCv1aQjPlkMQIg5XD8K-coQ3VShOsS-I';

const String kAdminContentUrl = '$kSupabaseUrl/functions/v1/admin-content';
const String kSendBroadcastUrl = '$kSupabaseUrl/functions/v1/send-broadcast';
const String kAdminStatsUrl = '$kSupabaseUrl/functions/v1/admin-stats';

const String kAdminKeyPref = 'admin_key';

// JARVIS palette (mirrors `J` in theme/jarvis_theme.dart).
const int kBrandBlue = 0xFF38BDF8;
const int kInk = 0xFFE0F2FE;
const int kMuted = 0xFF8FB8D6;
const int kBg = 0xFF020A18;
const int kLine = 0x407DD3FC;

/// Root categories used by the consumer app for push subscriptions.
const List<({int id, String name})> kPushCategories = [
  (id: 3, name: 'Квартира'),
  (id: 2, name: 'Работа'),
  (id: 14, name: 'Граница / таможня'),
  (id: 1, name: 'Авто'),
  (id: 13, name: 'Развлечения'),
  (id: 4, name: 'Услуги'),
  (id: 9, name: 'Продажа'),
  (id: 5, name: 'Подработка'),
];
