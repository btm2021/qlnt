# Operational Routes - Chi tiết quy trình vận hành

> Tài liệu bổ sung cho implementation_plan.md
> Focus: Routes và workflows cho các quy trình vận hành cụ thể

---

## 1. Quy trình Nhập hàng (Inbound Operations)

### 1.1. Routes

```
/purchasing                        → Quản lý đặt hàng NCC
├── /purchasing/po                 → Danh sách PO
├── /purchasing/po/new             → Tạo PO mới
├── /purchasing/po/:id             → Chi tiết PO
├── /purchasing/po/:id/edit        → Sửa PO (status = draft)
└── /purchasing/suppliers          → Danh sách NCC

/receiving                         → Nhận hàng & QC
├── /receiving                     → Dashboard nhận hàng
├── /receiving/pending             → PO chờ nhận
├── /receiving/session/new         → Bắt đầu phiên nhận hàng
├── /receiving/session/:id         → Đang nhận hàng (scanning mode)
├── /receiving/session/:id/qc      → Kiểm tra chất lượng
├── /receiving/session/:id/defects → Ghi nhận hàng lỗi
├── /receiving/session/:id/putaway → Cất hàng vào kệ
└── /receiving/history             → Lịch sử nhận hàng
```

### 1.2. Workflow: Nhận hàng từ NCC

```
┌─────────────────────────────────────────────────────────────────┐
│ BƯỚC 1: Chọn PO                                                 │
│ Route: /receiving/pending                                       │
│ Action: Chọn PO cần nhận → Navigate to /receiving/session/new   │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│ BƯỚC 2: Tạo phiên nhận hàng                                     │
│ Route: /receiving/session/new                                   │
│ Form: Chọn PO, ghi chú (số xe, tài xế NCC)                      │
│ Action: Tạo session → receiving_sessions table                  │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│ BƯỚC 3: Quét & Kiểm số lượng                                    │
│ Route: /receiving/session/:id                                   │
│ UI: Camera scanner + Product list                               │
│ Action:                                                         │
│   - Quét barcode hoặc chọn SKU                                  │
│   - Nhập qty_received                                           │
│   - So sánh với qty_ordered                                     │
│   - Highlight nếu thiếu/thừa                                    │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│ BƯỚC 4: QC - Kiểm tra chất lượng                                │
│ Route: /receiving/session/:id/qc                                │
│ Checklist per product:                                          │
│   □ Ngoại quan OK                                               │
│   □ Chức năng OK                                                │
│   □ Phụ kiện đầy đủ                                             │
│ Action: Nếu lỗi → Navigate to /receiving/session/:id/defects    │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│ BƯỚC 4b: Ghi nhận hàng lỗi (nếu có)                             │
│ Route: /receiving/session/:id/defects                           │
│ Form:                                                           │
│   - Chọn sản phẩm lỗi                                           │
│   - Chụp ảnh lỗi (FileUpload)                                   │
│   - Mô tả lỗi                                                   │
│   - Số lượng lỗi                                                │
│   - Action: Return to vendor / Accept with discount             │
│ Output: Tạo defect_reports record                               │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│ BƯỚC 5: Put-away - Cất hàng vào kệ                              │
│ Route: /receiving/session/:id/putaway                           │
│ UI: Product list with location assignment                       │
│ Action per item:                                                │
│   - In tem nhãn (nếu chưa có)                                   │
│   - Quét SKU → Quét location barcode                            │
│   - Confirm placement                                           │
│ Output: Update inventory.location                               │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│ BƯỚC 6: Hoàn thành                                              │
│ Action: Finalize session                                        │
│ Output:                                                         │
│   - Update inventory.quantity                                   │
│   - Create stock_movements (type: 'in')                         │
│   - Update po_items.quantity_received                           │
│   - Update PO status (partial/completed)                        │
└─────────────────────────────────────────────────────────────────┘
```

---

## 2. Quy trình Quản lý Kho (Warehouse Operations)

### 2.1. Routes

```
/warehouse                         → Dashboard kho
├── /warehouse/stock               → Xem tồn kho
├── /warehouse/stock/:productId    → Chi tiết tồn kho sản phẩm
├── /warehouse/locations           → Quản lý vị trí kệ
├── /warehouse/locations/map       → Sơ đồ kho
│
├── /warehouse/transfer            → Điều chuyển kho
│   ├── /warehouse/transfer/new    → Tạo phiếu điều chuyển
│   ├── /warehouse/transfer/:id    → Chi tiết phiếu
│   └── /warehouse/transfer/:id/receive → Xác nhận nhận hàng
│
├── /warehouse/cycle-count         → Kiểm kê
│   ├── /warehouse/cycle-count/new → Tạo phiên kiểm kê
│   ├── /warehouse/cycle-count/:id → Đang kiểm kê
│   └── /warehouse/cycle-count/:id/adjust → Điều chỉnh lệch
│
├── /warehouse/picking             → Soạn hàng
│   ├── /warehouse/picking         → Danh sách đơn cần soạn
│   ├── /warehouse/picking/:orderId → Soạn hàng cho đơn
│   └── /warehouse/picking/:orderId/pack → Đóng gói
│
└── /warehouse/returns             → Hàng trả về
    ├── /warehouse/returns         → Danh sách hàng trả
    └── /warehouse/returns/:id     → Xử lý hàng trả
```

### 2.2. Workflow: Điều chuyển kho

```
┌──────────────────┐     ┌──────────────────┐     ┌──────────────────┐
│ KHO NGUỒN        │     │ ĐANG VẬN CHUYỂN  │     │ KHO ĐÍCH         │
│                  │     │                  │     │                  │
│ Tạo phiếu DC     │────▶│ Shipper nhận     │────▶│ Thủ kho nhận     │
│ Xuất kho nguồn   │     │ Đang vận chuyển  │     │ Nhập kho đích    │
│                  │     │                  │     │                  │
└──────────────────┘     └──────────────────┘     └──────────────────┘

Route: /warehouse/transfer/new
├── Chọn: Kho nguồn, Kho đích
├── Chọn sản phẩm + số lượng
├── Ghi chú
└── Submit → Tạo transfer_orders record

Route: /warehouse/transfer/:id
├── Status: pending → picked → in_transit → received
├── Actions per status:
│   pending: Thủ kho nguồn bấm "Xuất kho"
│   picked: Shipper bấm "Nhận hàng"
│   in_transit: Shipper bấm "Đã giao đến kho đích"
│   received: Thủ kho đích bấm "Xác nhận nhận"
```

### 2.3. Workflow: Kiểm kê (Cycle Count)

```
Route: /warehouse/cycle-count/new
├── Chọn loại: Random 5 SKU / Full category / Full warehouse
├── Hệ thống generate danh sách cần kiểm
└── Tạo cycle_count_sessions record

Route: /warehouse/cycle-count/:id
├── Danh sách sản phẩm cần kiểm
├── Per item:
│   - System qty (ẩn)
│   - Input: Actual qty
│   - Input: Location verified? (checkbox)
└── Submit → Compare system vs actual

Route: /warehouse/cycle-count/:id/adjust
├── Hiển thị các item có variance
├── Per variance:
│   - System: 10, Actual: 8, Variance: -2
│   - Reason select: Theft / Damage / Miscount / Other
│   - Notes
├── Manager approval required for adjustment
└── Submit → Create stock_movements (type: 'adjust')
```

### 2.4. Workflow: Soạn hàng (Picking)

```
Route: /warehouse/picking
├── Filter: Đơn hàng status = 'approved'
├── Sort by: delivery_date ASC (giao sớm nhất trước)
├── Batch picking support: Chọn nhiều đơn cùng lúc
└── Action: Bắt đầu soạn

Route: /warehouse/picking/:orderId
├── Pick list:
│   - Product name, SKU
│   - Location (WH1-A-02)
│   - Qty to pick
│   - Checkbox: Picked
├── Walking route optimization (sort by location)
├── Scan verify: Quét SKU để confirm đúng hàng
└── Complete picking → Navigate to pack

Route: /warehouse/picking/:orderId/pack
├── Packing checklist:
│   □ Kiểm tra ngoại quan
│   □ Bọc màng PE
│   □ Bọc góc carton
│   □ Khung gỗ (nếu đi tỉnh)
│   □ Dán phiếu giao hàng
├── Print: Phiếu xuất kho, Phiếu giao hàng
├── Photo: Chụp ảnh đã đóng gói
└── Complete → Order status = 'packed'
```

---

## 3. Quy trình Giao vận (Delivery Operations)

### 3.1. Routes

```
/logistics                         → Dashboard logistics
├── /logistics/planning            → Lập kế hoạch giao hàng
│   ├── /logistics/planning        → Lịch giao hàng
│   ├── /logistics/planning/assign → Phân công shipper
│   └── /logistics/planning/routes → Tối ưu tuyến đường
│
├── /logistics/dispatch            → Điều phối
│   ├── /logistics/dispatch        → Danh sách đơn chờ giao
│   ├── /logistics/dispatch/handover → Bàn giao cho shipper
│   └── /logistics/dispatch/track  → Theo dõi realtime
│
├── /logistics/shipper             → App Shipper
│   ├── /logistics/shipper/today   → Đơn hôm nay
│   ├── /logistics/shipper/order/:id → Chi tiết đơn
│   ├── /logistics/shipper/order/:id/navigate → Bản đồ
│   ├── /logistics/shipper/order/:id/deliver → Giao hàng
│   ├── /logistics/shipper/order/:id/install → Lắp đặt
│   ├── /logistics/shipper/order/:id/complete → Nghiệm thu
│   └── /logistics/shipper/cod-report → Báo cáo COD
│
└── /logistics/returns             → Xử lý hoàn trả
    ├── /logistics/returns         → Danh sách đơn hoàn
    └── /logistics/returns/:id     → Chi tiết đơn hoàn
```

### 3.2. Workflow: Phân công & Bàn giao

```
Route: /logistics/planning/assign
┌─────────────────────────────────────────────────────────────────┐
│ Ngày: [2024-02-15]                                              │
├─────────────────────────────────────────────────────────────────┤
│ SHIPPER A          │ SHIPPER B          │ CHƯA PHÂN CÔNG        │
│ (3 đơn - Q1,Q3)    │ (2 đơn - Q7)       │                       │
│ ──────────────     │ ──────────────     │ ──────────────        │
│ ☐ SO-001 - Q1      │ ☐ SO-003 - Q7      │ ☐ SO-005 - Bình Dương │
│ ☐ SO-002 - Q3      │ ☐ SO-004 - Q7      │ ☐ SO-006 - Q9         │
│ ☐ SO-007 - Q1      │                    │                       │
└─────────────────────────────────────────────────────────────────┘
│ Drag & drop đơn hàng để phân công                               │
│ Auto-suggest: Gom đơn theo khu vực                              │
└─────────────────────────────────────────────────────────────────┘

Route: /logistics/dispatch/handover
┌─────────────────────────────────────────────────────────────────┐
│ BÀN GIAO CHO: Shipper A                                         │
├─────────────────────────────────────────────────────────────────┤
│ ☑ SO-001 - Sofa 3 chỗ (2 kiện)                                  │
│ ☑ SO-002 - Bàn trà + Kệ TV (3 kiện)                             │
│ ☑ SO-007 - Giường + Tủ (4 kiện)                                 │
├─────────────────────────────────────────────────────────────────┤
│ Tổng: 9 kiện                                                    │
│ [Shipper ký nhận: _____________]                                │
│                                                                 │
│ [In phiếu bàn giao]  [Xác nhận bàn giao]                        │
└─────────────────────────────────────────────────────────────────┘
```

### 3.3. Workflow: Shipper App - Giao hàng

```
Route: /logistics/shipper/today
┌─────────────────────────────────────────────────────────────────┐
│ Hôm nay: 15/02/2024                      Tổng: 3 đơn           │
├─────────────────────────────────────────────────────────────────┤
│ ⏰ 08:00-12:00                                                  │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ 🟡 SO-001                                                   │ │
│ │ Nguyễn Văn A - 0901234567                                   │ │
│ │ 123 Nguyễn Huệ, Q1                                          │ │
│ │ Sofa Da 3 Chỗ (1) - COD: 35,000,000                         │ │
│ │ [📍 Chỉ đường] [📞 Gọi] [▶ Bắt đầu]                          │ │
│ └─────────────────────────────────────────────────────────────┘ │
│ ⏰ 13:00-17:00                                                  │
│ ┌─────────────────────────────────────────────────────────────┐ │
│ │ ⚪ SO-002                                                   │ │
│ │ Trần Thị B - 0909876543                                     │ │
│ │ 456 Lê Lợi, Q3                                              │ │
│ └─────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘

Route: /logistics/shipper/order/:id/deliver
┌─────────────────────────────────────────────────────────────────┐
│ SO-001 - Đang giao                                              │
├─────────────────────────────────────────────────────────────────┤
│ CHECKLIST GIAO HÀNG:                                            │
│                                                                 │
│ ☑ 1. Đã gọi khách trước 30p                                     │
│ ☑ 2. Đã đến địa chỉ                                             │
│   [📷 Chụp ảnh trước tháo dỡ]                                   │
│   [Ảnh: ✓ 2 ảnh đã chụp]                                        │
│                                                                 │
│ ☐ 3. Vận chuyển vào nhà                                         │
│ ☐ 4. Tháo bao bì                                                │
│                                                                 │
│ [Tiếp tục → Lắp đặt]                                            │
└─────────────────────────────────────────────────────────────────┘

Route: /logistics/shipper/order/:id/install
┌─────────────────────────────────────────────────────────────────┐
│ SO-001 - Lắp đặt                                                │
├─────────────────────────────────────────────────────────────────┤
│ SẢN PHẨM: Sofa Da 3 Chỗ                                         │
│                                                                 │
│ HƯỚNG DẪN LẮP ĐẶT:                                              │
│ 1. Lắp chân ghế (6 chân)                                        │
│ 2. Gắn tựa tay (2 bên)                                          │
│ 3. Kiểm tra chức năng ngả lưng                                  │
│                                                                 │
│ ☐ Lắp đặt hoàn tất                                              │
│ ☐ Dọn dẹp bao bì                                                │
│ ☐ Vệ sinh khu vực                                               │
│                                                                 │
│ [Tiếp tục → Nghiệm thu]                                         │
└─────────────────────────────────────────────────────────────────┘

Route: /logistics/shipper/order/:id/complete
┌─────────────────────────────────────────────────────────────────┐
│ SO-001 - Nghiệm thu                                             │
├─────────────────────────────────────────────────────────────────┤
│ 📷 ẢNH HOÀN THIỆN (Bắt buộc):                                   │
│ [📷 Chụp ảnh sản phẩm trong phòng khách]                        │
│ [Ảnh: ✓ 3 ảnh đã chụp]                                          │
│                                                                 │
│ ✍️ CHỮ KÝ KHÁCH HÀNG:                                           │
│ ┌─────────────────────────────────────┐                         │
│ │                                     │                         │
│ │     [Signature Pad Canvas]          │                         │
│ │                                     │                         │
│ └─────────────────────────────────────┘                         │
│ [Xóa] [Ký lại]                                                  │
│                                                                 │
│ 💰 THU TIỀN COD: 35,000,000 VNĐ                                 │
│ ☑ Đã thu đủ                                                     │
│                                                                 │
│ [HOÀN THÀNH GIAO HÀNG]                                          │
└─────────────────────────────────────────────────────────────────┘
```

### 3.4. Workflow: Xử lý hoàn trả

```
Route: /logistics/returns
├── Filter: Lý do hoàn (Khách từ chối / Hàng lỗi / Sai địa chỉ)
├── Status: pending → inspecting → restocked / disposed
└── Actions: Nhập kho lại / Xử lý hàng lỗi

Route: /logistics/returns/:id
├── Thông tin đơn gốc
├── Lý do hoàn trả
├── Ảnh hàng trả về
├── Kiểm tra tình trạng:
│   ☐ Còn nguyên vẹn → Nhập kho lại
│   ☐ Hư hỏng nhẹ → Sửa chữa rồi nhập kho
│   ☐ Hư hỏng nặng → Xử lý / Thanh lý
└── Action: Quyết định xử lý
```

---

## 4. Quy trình Bảo hành & Sửa chữa (After-sales)

### 4.1. Routes

```
/service                           → Trung tâm dịch vụ
├── /service/tickets               → Danh sách ticket
│   ├── /service/tickets/new       → Tạo ticket mới
│   └── /service/tickets/:id       → Chi tiết ticket
│
├── /service/schedule              → Lịch kỹ thuật
│   ├── /service/schedule          → Calendar view
│   └── /service/schedule/assign   → Phân công KTV
│
├── /service/technician            → App Kỹ thuật viên
│   ├── /service/technician/today  → Lịch hôm nay
│   ├── /service/technician/job/:id → Chi tiết công việc
│   └── /service/technician/job/:id/complete → Hoàn thành
│
└── /service/parts                 → Quản lý linh kiện
    ├── /service/parts             → Tồn linh kiện
    └── /service/parts/request     → Yêu cầu linh kiện
```

### 4.2. Workflow: Xử lý ticket bảo hành

```
BƯỚC 1: Tiếp nhận
Route: /service/tickets/new
├── Tìm khách hàng (SĐT)
├── Chọn đơn hàng gốc (để xác định còn hạn BH)
├── Chọn sản phẩm bị lỗi
├── Mô tả lỗi + Upload ảnh
├── Phân loại:
│   - Bảo hành (lỗi sản xuất)
│   - Sửa chữa tính phí (lỗi người dùng)
└── Submit → Tạo ticket

BƯỚC 2: Phân công
Route: /service/schedule/assign
├── View: Calendar với tickets chưa assign
├── Drag ticket vào slot của KTV
├── Xem xét: Khu vực, kỹ năng KTV, tải trọng
└── Confirm → Gửi notification cho KTV

BƯỚC 3: Thực hiện
Route: /service/technician/job/:id
├── Check-in: GPS + Timestamp
├── Chẩn đoán: Xác nhận lỗi thực tế
├── Xử lý:
│   - Sửa tại chỗ
│   - Thay linh kiện
│   - Mang về xưởng
├── Linh kiện sử dụng: Chọn từ stock
├── Ảnh trước/sau
└── Khách ký xác nhận

BƯỚC 4: Đóng ticket
Route: /service/technician/job/:id/complete
├── Tóm tắt công việc đã làm
├── Chi phí (nếu có)
├── Thu tiền (nếu sửa chữa tính phí)
├── Đánh giá của khách (1-5 sao)
└── Submit → Đóng ticket
```

---

## 5. Database Tables bổ sung

```sql
-- Phiên nhận hàng
CREATE TABLE receiving_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  po_id UUID REFERENCES purchase_orders(id),
  branch_id UUID REFERENCES branches(id),
  status VARCHAR(20) CHECK (status IN ('in_progress', 'completed', 'cancelled')),
  notes TEXT,
  started_by UUID REFERENCES employees(id),
  started_at TIMESTAMPTZ DEFAULT NOW(),
  completed_at TIMESTAMPTZ
);

-- Chi tiết nhận hàng
CREATE TABLE receiving_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id UUID REFERENCES receiving_sessions(id),
  product_id UUID REFERENCES products(id),
  qty_expected INT,
  qty_received INT,
  qty_defect INT DEFAULT 0,
  location VARCHAR(20),
  qc_passed BOOLEAN DEFAULT true,
  notes TEXT
);

-- Báo cáo hàng lỗi
CREATE TABLE defect_reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  receiving_session_id UUID REFERENCES receiving_sessions(id),
  product_id UUID REFERENCES products(id),
  quantity INT,
  defect_type VARCHAR(50),
  description TEXT,
  photos TEXT[],
  action VARCHAR(20) CHECK (action IN ('return_vendor', 'accept_discount', 'dispose')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Phiên kiểm kê
CREATE TABLE cycle_count_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  branch_id UUID REFERENCES branches(id),
  type VARCHAR(20) CHECK (type IN ('random', 'category', 'full')),
  status VARCHAR(20) CHECK (status IN ('in_progress', 'pending_approval', 'approved', 'cancelled')),
  created_by UUID REFERENCES employees(id),
  approved_by UUID REFERENCES employees(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  completed_at TIMESTAMPTZ
);

-- Chi tiết kiểm kê
CREATE TABLE cycle_count_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  session_id UUID REFERENCES cycle_count_sessions(id),
  product_id UUID REFERENCES products(id),
  location VARCHAR(20),
  system_qty INT,
  actual_qty INT,
  variance INT GENERATED ALWAYS AS (actual_qty - system_qty) STORED,
  reason VARCHAR(50),
  notes TEXT
);

-- Phiếu điều chuyển kho
CREATE TABLE transfer_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code VARCHAR(20) UNIQUE,
  from_branch_id UUID REFERENCES branches(id),
  to_branch_id UUID REFERENCES branches(id),
  status VARCHAR(20) CHECK (status IN ('pending', 'picked', 'in_transit', 'received', 'cancelled')),
  created_by UUID REFERENCES employees(id),
  picked_by UUID REFERENCES employees(id),
  received_by UUID REFERENCES employees(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  picked_at TIMESTAMPTZ,
  received_at TIMESTAMPTZ
);

-- Chi tiết điều chuyển
CREATE TABLE transfer_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  transfer_id UUID REFERENCES transfer_orders(id),
  product_id UUID REFERENCES products(id),
  quantity INT,
  received_qty INT
);

-- Lịch sử bàn giao shipper
CREATE TABLE shipper_handovers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  shipper_id UUID REFERENCES employees(id),
  handover_date DATE,
  total_orders INT,
  total_packages INT,
  signature_url TEXT,
  handed_by UUID REFERENCES employees(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Linh kiện bảo hành
CREATE TABLE service_parts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code VARCHAR(50) UNIQUE,
  name VARCHAR(200),
  compatible_products UUID[],
  quantity INT,
  unit_cost DECIMAL(15,2),
  is_active BOOLEAN DEFAULT true
);

-- Linh kiện sử dụng
CREATE TABLE service_parts_usage (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  ticket_id UUID REFERENCES warranty_tickets(id),
  part_id UUID REFERENCES service_parts(id),
  quantity INT,
  unit_cost DECIMAL(15,2)
);
```

---

## 6. Components bổ sung

| Component | Path | Mô tả |
|-----------|------|-------|
| ReceivingScanner | `src/components/receiving/ReceivingScanner.jsx` | Camera + manual input |
| QCChecklist | `src/components/receiving/QCChecklist.jsx` | Checklist kiểm tra chất lượng |
| LocationPicker | `src/components/warehouse/LocationPicker.jsx` | Chọn vị trí kệ |
| WarehouseMap | `src/components/warehouse/WarehouseMap.jsx` | Sơ đồ kho interactive |
| PickingList | `src/components/warehouse/PickingList.jsx` | Danh sách soạn hàng |
| PackingChecklist | `src/components/warehouse/PackingChecklist.jsx` | Checklist đóng gói |
| ShipperAssignment | `src/components/logistics/ShipperAssignment.jsx` | Drag-drop phân công |
| DeliveryChecklist | `src/components/delivery/DeliveryChecklist.jsx` | Steps giao hàng |
| InstallGuide | `src/components/delivery/InstallGuide.jsx` | Hướng dẫn lắp đặt |
| TechnicianSchedule | `src/components/service/TechnicianSchedule.jsx` | Lịch KTV |
| PartsSelector | `src/components/service/PartsSelector.jsx` | Chọn linh kiện sử dụng |
