# OmniChat (Chatwoot Edition)

**OmniChat** là nền tảng chăm sóc khách hàng đa kênh (Omnichannel Support Desk) được tùy biến và phát triển dựa trên mã nguồn mở **Chatwoot v4.16.2**, tối ưu hóa thương hiệu, giao diện tiếng Việt và tích hợp các kênh/nghiệp vụ đặc thù cho doanh nghiệp tại Việt Nam (như **Zalo OA**, **tự động hủy gán hội thoại**, tùy biến **Super Admin**).

---

## Tính năng nổi bật (Phiên bản tùy biến OmniChat)

### 1. Tích hợp kênh Zalo OA (Zalo Official Account)
- Hỗ trợ kết nối và quản lý hộp thư từ **Zalo OA** trực tiếp trên giao diện OmniChat.
- Nhận và phản hồi tin nhắn hai chiều qua webhook Zalo (`Webhooks::ZaloController`, `Webhooks::ZaloEventsJob`).
- Tự động xử lý thông tin người dùng, ảnh đại diện, gửi/nhận tin nhắn qua `Zalo::OaClient`, `Zalo::IncomingMessageService`, `Zalo::SendOnZaloService`.
- Hỗ trợ lưu trữ và tự động làm mới Access Token / Refresh Token (`Zalo::RefreshTokensService`).

### 2. Tự động hủy gán hội thoại (Auto-Unassign)
- Cấu hình trực tiếp trong **Cài đặt tài khoản** (`AutoUnassign.vue`, `AccountSettingsSchema`).
- Tự động quét và hủy gán nhân viên khỏi các cuộc hội thoại không hoạt động theo khoảng thời gian cấu hình thông qua `Account::ConversationsUnassignmentSchedulerJob` và `Conversations::UnassignmentJob`.

### 3. Thương hiệu OmniChat & Việt hóa
- Đồng bộ nhận diện thương hiệu **OmniChat** (`config/installation_config.yml`, `public/brand-assets/logo.svg`, `public/brand-assets/logo_dark.svg`, mẫu email và trang onboarding).
- Tùy chỉnh giao diện **Super Admin** với cấu hình Tailwind riêng (`tailwind.superadmin.config.js`, `superadmin.scss`).
- Việt hóa chi tiết các màn hình Dashboard, Cài đặt tài khoản, Thuộc tính tùy chỉnh, Super Admin và thông báo hệ thống (`config/locales/vi.yml`, `app/javascript/dashboard/i18n/locale/vi/`).

### 4. Hệ thống chăm sóc khách hàng đa kênh cốt lõi (từ Chatwoot v4.16.2)
- **Đa kênh tập trung:** Website Live Chat, Email, Facebook Messenger, Instagram, WhatsApp, Telegram, Line, SMS, API và Zalo OA.
- **Trợ lý AI Captain:** Hỗ trợ tự động hóa phản hồi, quản lý tài liệu tri thức và câu trả lời gợi ý.
- **Cổng Trung tâm Trợ giúp (Help Center):** Xuất bản bài viết hướng dẫn, FAQ cho khách hàng tự tra cứu.
- **Cộng tác & Năng suất:** Ghi chú nội bộ (Private Notes), `@mentions`, Nhãn (Labels), Câu trả lời soạn sẵn (Canned Responses), Đội nhóm (Teams), Tự động hóa (Automation Rules), Giờ làm việc (Business Hours), Chế độ xem/bộ lọc tùy chỉnh.
- **Quản lý khách hàng & Báo cáo:** Hồ sơ liên hệ, Thuộc tính tùy chỉnh (Custom Attributes), Chiến dịch (Campaigns), Báo cáo Live View, CSAT, báo cáo theo nhân viên/inbox/nhãn/đội nhóm.

---

## Công nghệ sử dụng

- **Backend:** Ruby on Rails, PostgreSQL, Redis, Sidekiq
- **Frontend:** Vue 3 (`<script setup>`), Vite, Tailwind CSS
- **Tích hợp & Triển khai:** Docker / Docker Compose, Overmind / Procfile

---

## Hướng dẫn cài đặt & phát triển cục bộ

### 1. Yêu cầu môi trường
- **Ruby:** đúng phiên bản trong `.ruby-version` (khuyến nghị quản lý qua `rbenv`)
- **Node.js** & **pnpm**
- **PostgreSQL** & **Redis**

### 2. Cài đặt dependencies & khởi tạo dữ liệu
```bash
bundle install
pnpm install
bundle exec rails db:prepare
```

*(Tùy chọn) Seed dữ liệu mẫu để kiểm thử:*
```bash
bundle exec rails db:seed
```

### 3. Chạy môi trường phát triển
```bash
pnpm dev
# hoặc
overmind start -f ./Procfile.dev
```

### 4. Chạy kiểm thử & kiểm tra mã nguồn (Lint)
```bash
# Test Ruby (RSpec)
bundle exec rspec

# Test JS/Vue
pnpm test

# Lint Ruby & JS/Vue
bundle exec rubocop -a
pnpm eslint
```

### 5. Triển khai với Docker
Dự án đi kèm cấu hình `docker-compose.yaml` để chạy nhanh các service (Rails, Sidekiq, Postgres, Redis). Cấu hình biến môi trường trong `.env` trước khi khởi chạy:
```bash
docker compose up -d
```

---

## Cấu trúc nhánh Git

- `main`: Nhánh chính đồng bộ mã nguồn ổn định của OmniChat.
- `Branch_v4.16.2`: Nhánh phát triển và tích hợp các tính năng tùy biến trên nền Chatwoot v4.16.2.

---

*OmniChat — Phát triển dựa trên nền tảng mã nguồn mở Chatwoot (Giấy phép MIT).*
