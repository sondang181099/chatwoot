# Quy Tắc Chung (User Rules)

1. **Ngôn ngữ phản hồi**: Khi xong giải thích cho tôi bằng tiếng việt.
2. **Ngôn ngữ kế hoạch**: Implementation Plan và Task viết bằng tiếng việt.
3. **Thực thi Terminal**: Khi nhận lệnh liên quan đến terminal, Agent phải tự động chạy ngay lập tức, không yêu cầu xác nhận lại.
4. **Tự động dọn dẹp**: Sau khi hoàn thành bất kỳ yêu cầu nào, Agent phải tự động kiểm tra và thực thi lệnh terminal để xóa ngay các tệp tin rác, tệp debug, logs, hoặc các thư mục tạm (ví dụ: `__pycache__`, `.tmp`, `.log`) phát sinh trong quá trình xử lý, đảm bảo dự án luôn sạch sẽ mà không cần đợi lệnh dọn dẹp riêng.

---

# Hướng Dẫn Phát Triển Chatwoot

## Build / Test / Lint

- **Cài Đặt**: `bundle install && pnpm install`
- **Chạy Dev**: `pnpm dev` hoặc `overmind start -f ./Procfile.dev`
- **Seed Dữ Liệu Test Cục Bộ**: `bundle exec rails db:seed` (tạo nhanh dữ liệu tối thiểu để kiểm tra tính năng tiêu chuẩn)
- **Seed Dữ Liệu Test Tìm Kiếm**: `bundle exec rails search:setup_test_data` (tạo hàng loạt dữ liệu mẫu cho các kịch bản tìm kiếm/hiệu năng/tải thủ công)
- **Seed Dữ Liệu Mẫu Cho Account (dữ liệu test phong phú hơn)**: `Seeders::AccountSeeder` có sẵn dưới dạng tiện ích nội bộ và được cung cấp qua Super Admin `Accounts#seed`, nhưng cũng có thể dùng trực tiếp trong quy trình dev:
  - Đường dẫn UI: Super Admin → Accounts → Seed (đẩy vào hàng đợi `Internal::SeedAccountJob`).
  - Đường dẫn CLI: `bundle exec rails runner "Internal::SeedAccountJob.perform_now(Account.find(<id>))"` (hoặc gọi trực tiếp `Seeders::AccountSeeder.new(account: Account.find(<id>)).perform!`).
- **Lint JS/Vue**: `pnpm eslint` / `pnpm eslint:fix`
- **Lint Ruby**: `bundle exec rubocop -a`
- **Test JS**: `pnpm test` hoặc `pnpm test:watch`
- **Test Ruby**: `bundle exec rspec spec/path/to/file_spec.rb`
- **Test Đơn Lẻ**: `bundle exec rspec spec/path/to/file_spec.rb:LINE_NUMBER`
- **Chạy Dự Án**: `overmind start -f Procfile.dev`
- **Phiên Bản Ruby**: Quản lý Ruby qua `rbenv` và cài đặt phiên bản được liệt kê trong `.ruby-version` (vd: `rbenv install $(cat .ruby-version)`)
- **Thiết lập rbenv**: Trước khi chạy bất kỳ lệnh `bundle` hoặc `rspec` nào, khởi tạo rbenv trong shell (`eval "$(rbenv init -)"`) để đảm bảo dùng đúng phiên bản Ruby/Bundler
- Luôn ưu tiên dùng `bundle exec` cho các tác vụ Ruby CLI (rspec, rake, rubocop, v.v.)

## Phong Cách Code

- **Ruby**: Tuân thủ quy tắc RuboCop (độ dài dòng tối đa 150 ký tự)
- **Vue/JS**: Sử dụng ESLint (Airbnb base + Vue 3 recommended)
- **Vue Components**: Dùng PascalCase
- **Events**: Dùng camelCase
- **I18n**: Không dùng chuỗi thô trong template; sử dụng i18n
- **Xử Lý Lỗi**: Dùng custom exceptions (`lib/custom_exceptions/`)
- **Models**: Validate presence/uniqueness, thêm index phù hợp
- **An Toàn Kiểu**: Dùng PropTypes trong Vue, strong params trong Rails
- **Đặt Tên**: Dùng tên rõ ràng, mô tả với cách viết hoa nhất quán
- **Vue API**: Luôn dùng Composition API với `<script setup>` ở đầu file

## Styling

- **Chỉ Dùng Tailwind**:  
  - Không viết custom CSS  
  - Không dùng scoped CSS  
  - Không dùng inline styles  
  - Luôn sử dụng Tailwind utility classes  
- **Màu Sắc**: Tham khảo `tailwind.config.js` để biết định nghĩa màu

## Hướng Dẫn Chung

- Ưu tiên thay đổi nhỏ nhất sẵn sàng cho production để giải quyết vấn đề hiện tại.
- Xây dựng cho đường dẫn production trước. Không thêm các guard, fallback, retry hoặc xử lý edge-case trừ khi caller thực sự có thể gặp trường hợp đó hoặc production đã chứng minh là cần thiết.
- Khi một trạng thái không thể xảy ra hoặc cấu hình sai cho thấy lỗi setup/deployment, hãy để nó báo lỗi rõ ràng thay vì âm thầm bỏ qua.
- Với các cấu hình nội bộ/bị khóa phải tồn tại trong production, ưu tiên đọc trực tiếp (`find`, `find_by!`, required hash keys) thay vì fallback ngầm.
- Không thêm validation hoặc kiểm tra response trừ khi code sử dụng kết quả đó hoặc việc kiểm tra thay đổi hành vi một cách có ý nghĩa.
- Ưu tiên dependency/thư viện client có sẵn trong repo thay vì tự viết code giao thức cho auth, signing, parsing hoặc API plumbing.
- Tránh các private helper chỉ dùng một lần trừ khi chúng ẩn đi độ phức tạp thực sự hoặc làm cho luồng chính dễ đọc hơn đáng kể.
- Ưu tiên code tối giản, dễ đọc hơn là trừu tượng hóa phức tạp; rõ ràng hơn là khéo léo
- Chia nhỏ các tác vụ phức tạp thành các đơn vị nhỏ, có thể kiểm thử
- Lặp lại sau khi xác nhận
- Tránh viết specs trừ khi được yêu cầu rõ ràng
- Trong specs, tránh dùng helper method tùy chỉnh cho setup/dữ liệu. Ưu tiên giá trị `let` và setup trực tiếp cho từng ví dụ; chỉ thêm helper khi nó loại bỏ sự lặp lại phức tạp có ý nghĩa.
- Xóa code chết/không thể truy cập/không dùng đến
- Không viết nhiều phiên bản hoặc bản sao lưu cho cùng một logic — chọn cách tốt nhất và triển khai nó
- Ưu tiên `with_modified_env` (từ spec helpers) thay vì stub `ENV` trực tiếp trong specs
- Specs trong môi trường song song/reloading: ưu tiên so sánh `error.class.name` thay vì so sánh hằng class khi kiểm tra lỗi được raise

## Quy Trình Codex Worktree

- Dùng git worktree + branch riêng biệt cho mỗi tác vụ để giữ các thay đổi được cô lập.
- Giữ thiết lập cục bộ dành riêng cho Codex dưới `.codex/` và dùng `Procfile.worktree` để điều phối quy trình worktree.
- Quy trình thiết lập trong `.codex/environments/environment.toml` nên tự động tạo các giá trị DB/port riêng cho từng worktree (Rails, Vite, Redis DB index) để tránh xung đột.
- Khởi động mỗi worktree với socket/title Overmind riêng để nhiều instance có thể chạy cùng lúc.

## Commit Messages

- Ưu tiên Conventional Commits: `type(scope): subject` (scope là tùy chọn)
- Ví dụ: `feat(auth): add user authentication`
- Không đề cập đến Claude trong commit messages

## Định Dạng Mô Tả PR

- Bắt đầu bằng một đoạn văn ngắn, hướng đến người dùng mô tả thay đổi sản phẩm.
- Thêm phần `Closes` với các liên kết issue liên quan (GitHub, Linear, v.v.).
- Với PR tính năng, thêm `How to test` từ góc độ sản phẩm/UX.
- Với PR sửa lỗi, dùng `How to reproduce` khi hữu ích.
- Có thể thêm phần `What changed` để nêu bật các điểm triển khai.
- Không thêm phần `How this was tested` liệt kê specs/lệnh.

## Đặc Thù Dự Án

- **Dịch Thuật**:
  - Với các thay đổi sản phẩm và chuỗi nguồn, chỉ cập nhật `en.yml` và `en.json`; các ngôn ngữ khác được xử lý qua Crowdin và cộng đồng
  - Các PR đồng bộ bản dịch do Crowdin tạo có thể cập nhật các tệp locale không phải tiếng Anh; không gắn cờ những thay đổi đó chỉ vì sửa đổi tệp locale đã dịch
  - Backend i18n → `en.yml`, Frontend i18n → `en.json`
- **Frontend**:
  - Dùng `components-next/` cho bong bóng tin nhắn (phần còn lại đang bị loại bỏ dần)

## Thực Hành Tốt Với Ruby

- Dùng định nghĩa `module/class` gọn; tránh kiểu lồng nhau

## Ghi Chú Về Enterprise Edition

- Chatwoot có một lớp Enterprise dưới `enterprise/` mở rộng/ghi đè code OSS.
- Khi bạn thêm hoặc sửa đổi chức năng cốt lõi, luôn kiểm tra các tệp tương ứng trong `enterprise/` và giữ hành vi tương thích.
- Tuân thủ các thực hành phát triển Enterprise được ghi lại tại:
  - https://chatwoot.help/hc/handbook/articles/developing-enterprise-edition-features-38

Danh sách kiểm tra thực tế cho mọi thay đổi ảnh hưởng đến logic cốt lõi hoặc API công khai
- Tìm kiếm các tệp liên quan trong cả hai cây trước khi chỉnh sửa (vd: `rg -n "FooService|ControllerName|ModelName" app enterprise`).
- Nếu thêm endpoint, service hoặc model mới, cân nhắc xem Enterprise có cần:
  - Ghi đè (vd: `enterprise/app/...`), hoặc
  - Điểm mở rộng (vd: `prepend_mod_with`, hooks, configuration) để tránh fork cứng.
- Tránh hardcode hành vi cụ thể cho instance hoặc gói trong OSS; ưu tiên configuration, feature flags hoặc điểm mở rộng được Enterprise sử dụng.
- Giữ hợp đồng request/response ổn định giữa OSS và Enterprise; cập nhật cả hai bộ routes/controllers khi giới thiệu API mới.
- Khi đổi tên/di chuyển code dùng chung, phản ánh thay đổi tương ứng trong `enterprise/` để tránh lệch pha.
- Tests: Thêm specs dành riêng cho Enterprise dưới `spec/enterprise`, phản ánh cấu trúc spec OSS khi phù hợp.
- Khi sửa đổi các tính năng OSS hiện có cho hành vi chỉ dành cho Enterprise, thêm một Enterprise module (qua `prepend_mod_with`/`include_mod_with`) thay vì chỉnh sửa trực tiếp tệp OSS—đặc biệt với policies, controllers và services. Với các tính năng độc quyền của Enterprise, đặt code trực tiếp dưới `enterprise/`.

## Ghi Chú Về Branding / White-labeling

- Với các chuỗi hướng đến người dùng hiện chứa "Chatwoot" nhưng cần thích ứng với các bản cài đặt có thương hiệu/tự lưu trữ, ưu tiên áp dụng `replaceInstallationName` từ `shared/composables/useBranding` trong tầng UI (ví dụ nhãn tooltip và gợi ý) thay vì thêm chuỗi sao chép cứng mang thương hiệu cụ thể.
