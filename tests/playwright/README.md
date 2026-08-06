# Kiểm thử E2E Chatwoot

Khung kiểm thử đầu-cuối (End-to-end) cho Chatwoot sử dụng mô hình Object Model (Component Object Model pattern).

## Cài đặt

```bash
# Cài đặt các phụ thuộc
pnpm install

# Cài đặt trình duyệt Playwright
npx playwright install

# Cấu hình môi trường
cp .env.example .env
```

Chỉnh sửa `.env` với URL và thông tin đăng nhập instance Chatwoot của bạn.

## Cách sử dụng

```bash
# Chạy tất cả các bài kiểm thử
pnpm run playwright:run

# Chạy bài kiểm thử ở chế độ UI
pnpm run playwright:open

# Lint các bài kiểm thử và page objects
pnpm run lint

# Tạo mã kiểm thử
pnpm run playwright:codegen
```

## Cấu trúc dự án

```
tests/playwright/
├── components/
│   ├── api/              # Các component tương tác API
│   └── ui/               # Page objects giao diện
├── tests/
│   └── e2e/
│       ├── api/          # Các bài kiểm thử API thuần
│       └── ui/           # Các bài kiểm thử giao diện
├── utils/                # Các tiện ích và helper dùng chung
├── response-schemas/     # Schema phản hồi API để xác thực
├── fixtures/             # Fixtures cho bài kiểm thử
└── helpers/              # Các hàm helper
```

## Tài liệu

Xem [DOCS.md](./DOCS.md) để có hướng dẫn kiểm thử đầy đủ bao gồm các mẫu, quy ước và xử lý sự cố.

## Cấu hình

Xem `.env.example` để biết danh sách đầy đủ các biến.
