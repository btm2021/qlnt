# Hướng Dẫn Triển Khai Hệ Thống (Developer Manual)

Tài liệu này hướng dẫn chi tiết từng bước triển khai hệ thống cho lập trình viên (Developer).
**Mục tiêu**: Xây dựng một WebApp "Modern, Clean & Fast" phục vụ vận hành.

---

## 1. Tech Stack & Architecture

### Core Stack
- **Frontend**: Vite + Preact (cho hiệu năng cao nhất)
- **Language**: JavaScript (ESModule)
- **Styling**: Tailwind CSS + shadcn/ui (hệ thống components chuẩn)
- **State Management**: Preact Signals (nhẹ, reactive)
- **Backend & Database**: Supabase (PostgreSQL + Auth + Realtime)
- **Icons**: Lucide React

### Design System: "Minimalist Operator"
Chúng ta sẽ triển khai theo phong cách **"Minimalist Operator"**: Tập trung vào dữ liệu, giảm thiểu nhiễu, tối ưu thao tác nhanh.

- **Theme**: Light mode mặc định (hỗ trợ Dark mode).
- **Colors**:
  - Primary: `Zinc-950` (Đen than chì) - Tạo cảm giác chuyên nghiệp, chắc chắn.
  - Accent: `Blue-600` - Dùng cho actions chính (Save, Confirm).
  - Background: `Zinc-50` (Xám rất nhạt) - Giảm mỏi mắt so với trắng tinh.
  - Status Colors:
    - Success: `Emerald-600` (Xanh lá trầm)
    - Warning: `Amber-500`
    - Error: `Rose-600`
- **Typography**: `Inter` hoặc `Plus Jakarta Sans`. Font số (giá, số lượng) dùng `JetBrains Mono` hoặc `Roboto Mono`.
- **Spacing**: Compact (để hiển thị nhiều dữ liệu hơn trên màn hình quản lý).
- **Shadows**: Soft & Diffused (`shadow-sm`, `shadow-md` của Tailwind).

---

## 2. Giai đoạn 1: Database Setup (Supabase)

*Mục tiêu: Có backend API sẵn sàng.*

### Bước 1.1: Khởi tạo Project
1. Vào [database.new](https://database.new) tạo project mới.
2. Lưu lại `SUPABASE_URL` và `SUPABASE_ANON_KEY`.

### Bước 1.2: Chạy Migration
Vào SQL Editor trên Dashboard Supabase, copy và chạy lần lượt các file trong `docs/`:
1. `01_database_schema.sql` (Tạo bảng).
2. `02_rls_policies.sql` (Phân quyền).

### Bước 1.3: Seed Data (Dữ liệu mẫu)
Chạy script sau để tạo Admin user và chi nhánh mẫu:

```sql
-- Tạo tài khoản Admin (password cần user tự tạo manual qua Authentication tab hoặc API)
INSERT INTO auth.users (id, email) VALUES ('uuid-admin', 'admin@store.com');

-- Tạo chi nhánh
INSERT INTO branches (code, name, type) VALUES 
('CN1', 'Showroom Quận 1', 'showroom'),
('KHO', 'Kho Tổng', 'warehouse');

-- Tạo nhân viên Admin link với auth user
INSERT INTO employees (auth_id, code, name, role, branch_id) VALUES 
('uuid-admin', 'AD01', 'Administrator', 'admin', (SELECT id FROM branches WHERE code='CN1'));
```

---

## 3. Giai đoạn 2: Frontend Setup

*Mục tiêu: Source code base chạy được.*

### Bước 2.1: Khởi tạo Vite
```bash
# Terminal
npm create vite@latest furniture-store -- --template preact
cd furniture-store
npm install
```

### Bước 2.2: Cài đặt Dependencies
```bash
# Core & UI
npm install tailwindcss postcss autoprefixer clsx tailwind-merge class-variance-authority lucide-preact

# State & Router
npm install @preact/signals wouter

# Supabase
npm install @supabase/supabase-js

# UI Utils
npm install date-fns cc
```

### Bước 2.3: Config Tailwind (`tailwind.config.js`)
Copy cấu hình màu chuẩn "Minimalist Operator":

```javascript
/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{js,ts,jsx,tsx}"],
  theme: {
    extend: {
      colors: {
        background: "hsl(var(--background))",
        foreground: "hsl(var(--foreground))",
        primary: {
          DEFAULT: "hsl(var(--primary))",
          foreground: "hsl(var(--primary-foreground))",
        },
        // ... Thêm các biến CSS variable chuẩn của shadcn
      }
    },
  },
  plugins: [],
}
```

---

## 4. Giai đoạn 3: Core modules Implementation

*Triển khai theo thứ tự ưu tiên: Auth -> Data cơ bản -> Nghiệp vụ*

### Bước 3.1: Authentication & Layout
1. **Supabase Client**: Tạo `src/lib/supabase.js`.
2. **Auth Store**: Tạo `src/store/auth.js` dùng signals để lưu user session.
3. **Login Page**: Giao diện đơn giản, căn giữa, logo to.
4. **App Shell**: 
   - Sidebar cố định bên trái (Icons: Lucide).
   - Header cố định bên trên.
   - Main content scrollable.

### Bước 3.2: Module Sản phẩm & Kho (Inventory)
*Vì không có sản phẩm thì không bán được hàng.*
1. **Product List**: Dùng Table (DataTable components).
   - Cột: Ảnh (nhỏ), Tên (đậm), SKU (mono font), Giá bán, Tồn kho (Badge màu).
2. **Product Form**: Form nhập liệu sản phẩm mới.
3. **Inventory View**: Bảng tồn kho real-time (Quantity).

### Bước 3.3: Module Bán hàng (POS)
*Giao diện phức tạp nhất.*
1. **Layout chia đôi**:
   - Trái (65%): Grid sản phẩm (Có Search bar to ở trên).
   - Phải (35%): Giỏ hàng & Thanh toán.
2. **Logic Giỏ hàng**:
   - Lưu vào `localStorage` phòng khi F5.
   - Tính toán tổng tiền, chiết khấu tự động.

### Bước 3.4: Module Giao vận (Delivery)
1. **Kanban Board**:
   - Các cột: Chờ lấy | Đang giao | Hoàn thành.
   - Card đơn hàng: Hiển thị ngắn gọn (Mã đơn + Địa chỉ).
2. **Shipper View** (Mobile first):
   - Nút to, dễ bấm.
   - Chức năng Upload ảnh & Ký tên.

---

## 5. Quy tắc Code (Best Practices)

1. **Folder Structure**:
   ```
   src/
     components/  # UI components tái sử dụng (Button, Input, Table...)
     modules/     # Code nghiệp vụ (POS, Inventory, Orders...)
     lib/         # Helpers (Supabase, format currency...)
     store/       # Global state (Signals)
   ```

2. **Supabase Calls**:
   - Luôn wrap trong `try/catch`.
   - Viết các hàm data access trong `services/` (VD: `services/productService.js`) thay vì gọi trực tiếp trong Component.

3. **Performance**:
   - Dùng `useSignal` thay vì `useState` cho các biến thay đổi nhanh (input forms).
   - Lazy load các route lớn (VD: Chart báo cáo).

---

## 6. Hướng dẫn UI/UX (Chi tiết)

### Button
- **Primary**: Background đen (`bg-zinc-950`), chữ trắng, bo góc nhẹ (`rounded-md`).
- **Secondary**: Viền xám (`border border-zinc-200`), chữ đen.
- **Destructive**: Chữ đỏ hoặc nền đỏ nhạt.

### Table
- Header: Chữ hoa nhỏ (`uppercase text-xs text-zinc-500`).
- Row: Hover bg xám nhạt (`hover:bg-zinc-50`).
- Cell: Padding vừa phải (`px-4 py-3`).

### Validations
- Dùng Toast message (góc phải trên) để thông báo thành công/lỗi.
- Field lỗi hiển thị viền đỏ + text đỏ nhỏ bên dưới.

---

## 7. Checklist bàn giao

- [ ] DB Schema đã sync lên Supabase.
- [ ] RLS Policies đã bật (an toàn dữ liệu).
- [ ] Chức năng Login/Logout hoạt động.
- [ ] POS: Tạo được đơn hàng -> Trừ kho.
- [ ] Warehouse: Nhập được hàng -> Tăng kho.
- [ ] Delivery: Shipper upload được ảnh POD.
- [ ] Admin xem được báo cáo doanh thu cơ bản.

---

*Tài liệu này dùng kèm với `05_component_specs.md` và `04_api_documentation.md` để triển khai chính xác chi tiết kỹ thuật.*
