# EKB Admin (web + Android)

Админ-панель для EKB Kyrgyzdar:

- push-рассылки
- статистика
- карусель
- рекомендации
- жалобы / модерация

Backend: `https://ekbkyrgyz.site`  
Вход по `BROADCAST_ADMIN_KEY` (ключ вводится вручную, в репозиторий не кладётся).

## GitHub Pages

Сайт публикуется автоматически из ветки `main`:

`https://<github-user>.github.io/ekb-admin-web/`

После первого push включите **Settings → Pages → Source: GitHub Actions**.

## Локальный запуск (web)

```bash
flutter pub get
flutter run -d chrome --web-hostname localhost --web-port 8080
```

## Android APK

```bash
flutter build apk --release
```
