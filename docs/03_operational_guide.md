# Tài liệu Vận hành - Hệ thống Quản lý Cửa hàng Nội thất

## Mục lục

1. [Hướng dẫn chung](#1-hướng-dẫn-chung)
2. [Admin - Chủ cửa hàng](#2-admin---chủ-cửa-hàng)
3. [Manager - Cửa hàng trưởng](#3-manager---cửa-hàng-trưởng)
4. [Sales - Nhân viên kinh doanh](#4-sales---nhân-viên-kinh-doanh)
5. [Warehouse - Thủ kho](#5-warehouse---thủ-kho)
6. [Accountant - Kế toán](#6-accountant---kế-toán)
7. [Shipper - Giao hàng & Kỹ thuật](#7-shipper---giao-hàng--kỹ-thuật)

---

## 1. Hướng dẫn chung

### 1.1. Đăng nhập hệ thống

1. Truy cập: `https://[domain]/auth/login`
2. Nhập email và mật khẩu
3. Hệ thống tự động chuyển đến màn hình tương ứng với role

### 1.2. Giao diện chung

| Thành phần | Mô tả |
|------------|-------|
| **Sidebar** | Menu điều hướng chính |
| **Header** | Thông tin user, chi nhánh, thông báo |
| **Main Content** | Nội dung chính |
| **Quick Actions** | Các hành động nhanh (nút FAB trên mobile) |

### 1.3. Quy ước trạng thái đơn hàng

| Trạng thái | Ý nghĩa | Màu |
|------------|---------|-----|
| `draft` | Nháp | Xám |
| `pending_approval` | Chờ duyệt | Vàng |
| `approved` | Đã duyệt | Xanh dương |
| `picking` | Đang soạn hàng | Cam |
| `packed` | Đã đóng gói | Cam đậm |
| `delivering` | Đang giao | Tím |
| `delivered` | Đã giao | Xanh lá nhạt |
| `completed` | Hoàn thành | Xanh lá |
| `cancelled` | Đã hủy | Đỏ |

---

## 2. Admin - Chủ cửa hàng

### 2.1. Dashboard (`/dashboard`)

**Mục đích**: Tổng quan hoạt động kinh doanh

**Các chỉ số quan trọng**:
- Doanh thu hôm nay / tuần / tháng
- Số đơn hàng mới
- Cảnh báo tồn kho thấp
- Ticket bảo hành chưa xử lý

**Hành động hàng ngày**:
```
☐ 8:00  - Xem dashboard, kiểm tra doanh số hôm qua
☐ 9:00  - Duyệt các đơn hàng lớn (>10 triệu)
☐ 12:00 - Kiểm tra ticket bảo hành tồn đọng
☐ 17:00 - Xem báo cáo cuối ngày
```

### 2.2. Quản lý Nhân viên (`/employees`)

**Thêm nhân viên mới**:
1. Vào `/employees` → Bấm "Thêm nhân viên"
2. Nhập thông tin:
   - Mã NV (tự động hoặc nhập)
   - Họ tên, SĐT, Email
   - Role (vai trò)
   - Chi nhánh
   - Mức lương cứng, % hoa hồng
3. Bấm "Lưu" → Hệ thống gửi email đặt mật khẩu

**Phân quyền**:
| Role | Có thể làm |
|------|------------|
| admin | Mọi thứ |
| manager | Quản lý chi nhánh, duyệt đơn |
| sales | Bán hàng, xem KH của mình |
| warehouse | Quản lý kho |
| accountant | Tài chính, công nợ |
| shipper | Giao hàng, bảo hành |

### 2.3. Cấu hình Affiliate (`/settings/affiliate`)

**Thiết lập tỷ lệ hoa hồng**:
1. Vào `/settings/affiliate`
2. Cấu hình:
   - Tỷ lệ hoa hồng mặc định: 5%
   - Tỷ lệ theo hạng khách hàng (tùy chọn)
   - Điều kiện rút tiền tối thiểu
3. Bấm "Lưu cấu hình"

### 2.4. Báo cáo (`/reports`)

| Báo cáo | Đường dẫn | Nội dung |
|---------|-----------|----------|
| Doanh số | `/reports/sales` | Theo ngày/tuần/tháng, theo Sales, sản phẩm |
| Tồn kho | `/reports/inventory` | Hàng tồn, bán chậm, biến động |
| Affiliate | `/reports/affiliate` | Hiệu quả giới thiệu, hoa hồng |
| Nhân viên | `/reports/staff` | KPI, điểm đánh giá |

---

## 3. Manager - Cửa hàng trưởng

### 3.1. Dashboard Chi nhánh

**Chỉ xem được số liệu của chi nhánh mình phụ trách**

### 3.2. Duyệt đơn hàng

**Luồng duyệt đơn**:
1. Vào `/orders` → Filter "Chờ duyệt"
2. Xem chi tiết đơn hàng
3. Kiểm tra:
   - Tồn kho đủ không?
   - Giá bán hợp lý không?
   - Thông tin khách hàng đầy đủ?
4. Bấm "Duyệt" hoặc "Từ chối" (kèm lý do)

### 3.3. Phân công giao hàng

1. Vào `/delivery`
2. Chọn các đơn đã "Đóng gói"
3. Assign cho Shipper phù hợp
4. Hệ thống tự động thông báo cho Shipper

---

## 4. Sales - Nhân viên kinh doanh

### 4.1. Tạo đơn hàng (POS) (`/pos/new`)

**Bước 1: Tìm/Thêm khách hàng**
```
1. Nhập SĐT khách hàng
2. Nếu đã có → Hiển thị thông tin
3. Nếu chưa có → Form thêm mới
```

**Bước 2: Kiểm tra người giới thiệu**
```
! BẮT BUỘC hỏi khách: "Anh/Chị có ai giới thiệu không ạ?"
1. Nhập SĐT người giới thiệu vào ô "Ref_Code"
2. Hệ thống tự động:
   - Hiển thị tên người giới thiệu
   - Áp dụng giảm giá (nếu có chính sách)
   - Ghi nhận hoa hồng chờ duyệt
```

**Bước 3: Thêm sản phẩm**
```
1. Tìm sản phẩm (SKU, tên, hoặc quét mã)
2. Chọn số lượng
3. Kiểm tra tồn kho (real-time)
   - Xanh: Còn hàng tại CN này
   - Vàng: Còn hàng CN khác
   - Đỏ: Hết hàng hoàn toàn
```

**Bước 4: Áp dụng khuyến mãi**
```
1. Nhập mã Coupon (nếu có)
2. Hệ thống tự tính giảm giá
! KHÔNG được tự ý giảm giá ngoài Coupon
```

**Bước 5: Thông tin giao hàng**
```
1. Địa chỉ giao hàng (lấy mặc định hoặc nhập mới)
2. Ngày giao hàng (chọn từ lịch)
3. Khung giờ: Sáng (8-12h) / Chiều (13-17h)
4. Ghi chú đặc biệt:
   - "Hẻm nhỏ xe 3 gác vào được"
   - "Lên lầu 3 không thang máy"
   - "Gọi trước 30p"
```

**Bước 6: Thu tiền cọc**
```
1. Chọn hình thức: Tiền mặt / Chuyển khoản / Momo
2. Nhập số tiền cọc (>= 30% với đơn >10tr)
3. Bấm "Xác nhận thanh toán"
4. Trạng thái đơn → "Chờ duyệt"
```

### 4.2. Xem đơn hàng của mình (`/orders`)

- Chỉ xem được đơn hàng do mình tạo
- Theo dõi trạng thái giao hàng
- Xem lịch sử mua hàng của khách

### 4.3. Chăm sóc khách hàng

**Hệ thống tự động nhắc**:
- Khách mua >6 tháng → Gọi hỏi thăm, gợi ý bảo dưỡng
- Sinh nhật khách → Gửi tin nhắn chúc mừng + Voucher

**Tạo ticket bảo hành**:
1. Khách báo lỗi → Vào `/warranty` → Tạo ticket
2. Upload ảnh lỗi
3. Chọn loại: Bảo hành / Sửa chữa tính phí
4. Hệ thống tự động dispatch cho kỹ thuật

---

## 5. Warehouse - Thủ kho

### 5.1. Nhập hàng (`/inventory/receive`)

**Quy trình QC (Quality Control)**:

```
BƯỚC 1: Nhận hàng từ NCC
☐ Kiểm tra số lượng thùng/kiện
☐ Đối chiếu với PO (Đơn đặt hàng)

BƯỚC 2: Mở hàng & Kiểm tra
☐ Gỗ: Trầy xước, màu sơn, mối mọt
☐ Sofa/Vải: Đường may, vết bẩn, độ đàn hồi
☐ Phụ kiện: Ốc vít, tay nắm đủ

BƯỚC 3: Nhập liệu trên App
1. Chọn PO cần nhập
2. Quét mã Barcode hoặc chọn SKU
3. Nhập số lượng thực nhận
4. Nếu có lỗi:
   - Chụp ảnh
   - Chọn "Hàng lỗi"
   - Ghi chú chi tiết
5. Bấm "Xác nhận nhập kho"

BƯỚC 4: Dán tem & Cất kho
☐ In tem nhãn (nếu chưa có)
☐ Quét SKU → Quét vị trí kệ (VD: WH1-A-02)
☐ Xếp hàng đúng vị trí
```

### 5.2. Xuất hàng (Soạn đơn)

**Khi có đơn hàng mới đã duyệt**:

```
1. Nhận thông báo "Có đơn mới cần soạn"
2. In "Phiếu xuất kho kiêm vận chuyển"
3. Lấy hàng từ kệ theo danh sách
4. Kiểm tra ngoại quan lần cuối:
   - Sạch sẽ
   - Không trầy xước
   - Đủ phụ kiện

5. Đóng gói theo quy chuẩn:
   - Lớp 1: Màng co PE (chống bụi/nước)
   - Lớp 2: Carton bọc góc
   - Lớp 3: Khung gỗ (đơn đi tỉnh)

6. Dán phiếu giao hàng lên kiện
7. Chuyển qua khu vực chờ giao
8. Bấm "Đã đóng gói" trên App
```

### 5.3. Điều chuyển kho (`/inventory/transfer`)

```
1. Chọn kho nguồn → kho đích
2. Chọn sản phẩm cần chuyển
3. Nhập số lượng
4. Bấm "Tạo phiếu điều chuyển"
5. Kho đích nhận hàng → Xác nhận
```

### 5.4. Kiểm kê (`/inventory/count`)

**Chu kỳ**: Mỗi tuần kiểm 5-10 mã ngẫu nhiên

```
1. Hệ thống tạo danh sách kiểm kê
2. Đếm thực tế từng mã
3. Nhập số lượng thực tế
4. Nếu lệch:
   - Ghi lý do
   - Manager duyệt điều chỉnh
```

---

## 6. Accountant - Kế toán

### 6.1. Xác nhận thanh toán (`/finance/payments`)

**Đối soát chuyển khoản**:
1. Xem danh sách đơn "Chờ xác nhận thanh toán"
2. Kiểm tra trong tài khoản ngân hàng
3. Khớp mã giao dịch → Bấm "Xác nhận"

**Đối soát COD (tiền từ Shipper)**:
1. Shipper nộp tiền mặt cuối ngày
2. Đếm tiền, đối chiếu với danh sách đơn
3. Xác nhận từng đơn đã thu

### 6.2. Công nợ NCC (`/finance/payables`)

```
1. Xem báo cáo công nợ
2. Lập lịch thanh toán
3. Thực hiện thanh toán
4. Upload chứng từ
```

### 6.3. Tính lương thưởng (`/finance/payroll`)

**Cuối tháng**:
```
1. Hệ thống tự động tổng hợp:
   - Lương cứng mỗi NV
   - Doanh số & hoa hồng (Sales)
   - KPI & thưởng

2. Kế toán review & điều chỉnh (nếu cần)
3. Duyệt bảng lương
4. Xuất file chuyển khoản
```

### 6.4. Duyệt rút tiền Affiliate

```
1. Vào `/customers/affiliates`
2. Xem yêu cầu rút tiền
3. Kiểm tra số dư
4. Duyệt → Chuyển khoản cho khách
```

---

## 7. Shipper - Giao hàng & Kỹ thuật

### 7.1. Xem đơn cần giao (`/delivery`)

**Mỗi sáng**:
1. Mở App → Xem danh sách đơn hôm nay
2. Kiểm tra địa chỉ, tuyến đường
3. Nhận hàng từ kho
4. Kiểm đếm số kiện → Ký nhận

### 7.2. Giao hàng & Lắp đặt

**Quy trình từng đơn**:

```
BƯỚC 1: Trước khi đi
☐ Bấm "Bắt đầu giao" trên App
☐ Gọi khách trước 30 phút

BƯỚC 2: Đến nơi
☐ Bấm "Đã đến" (Check-in GPS)
☐ Chụp ảnh hàng TRƯỚC KHI tháo dỡ

BƯỚC 3: Vận chuyển vào nhà
☐ Đưa hàng vào vị trí khách chỉ định
☐ Tháo bao bì cẩn thận

BƯỚC 4: Lắp đặt
☐ Lắp ráp theo hướng dẫn
☐ Kiểm tra chức năng (ngăn kéo, cửa...)
☐ Dọn dẹp vệ sinh khu vực

BƯỚC 5: Nghiệm thu (BẮT BUỘC)
☐ Chụp ảnh sản phẩm hoàn thiện trong nhà khách
☐ Đưa App cho khách ký xác nhận
☐ Thu tiền COD (nếu có)
☐ Bấm "Hoàn thành"

! NẾU KHÔNG CÓ ẢNH + CHỮ KÝ → ĐƠN KHÔNG ĐƯỢC DUYỆT
```

### 7.3. Xử lý sự cố

| Sự cố | Xử lý |
|-------|-------|
| Hàng hỏng khi vận chuyển | Chụp ảnh, báo Manager ngay |
| Khách không có nhà | Gọi khách, chờ 15p, báo lại văn phòng |
| Khách từ chối nhận | Ghi lý do, chụp ảnh, mang hàng về kho |
| Không lắp được (sai kích thước...) | Liên hệ Sales để tư vấn khách |

### 7.4. Bảo hành / Sửa chữa

```
1. Nhận ticket bảo hành
2. Liên hệ khách hẹn lịch
3. Đến nhà khách
4. Check-in GPS
5. Thực hiện sửa chữa
6. Chụp ảnh trước/sau
7. Khách ký xác nhận
8. Đóng ticket
```

---

## Phụ lục A: Mã lỗi thường gặp

| Mã | Lỗi | Cách xử lý |
|----|-----|------------|
| E001 | Không đủ tồn kho | Kiểm tra kho khác hoặc đặt hàng NCC |
| E002 | SĐT khách không hợp lệ | Kiểm tra lại định dạng 10 số |
| E003 | Coupon hết hạn | Thông báo khách, đề xuất mã khác |
| E004 | Chưa thu đủ cọc | Thu thêm hoặc đơn không được duyệt |

## Phụ lục B: Hotline hỗ trợ

| Vấn đề | Liên hệ |
|--------|---------|
| Lỗi App | IT Support: [số ĐT] |
| Nghiệp vụ bán hàng | Manager chi nhánh |
| Kỹ thuật sản phẩm | Nhà cung cấp |
