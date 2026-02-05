# Component Specifications

## Overview
Tài liệu này mô tả chi tiết các components cần thiết cho WebApp.

---

## 1. Layout Components

### 1.1. MainLayout
**Path**: `src/components/layout/MainLayout.jsx`

```
┌────────────────────────────────────────────────────┐
│ Header                                              │
├──────────┬─────────────────────────────────────────┤
│          │                                          │
│ Sidebar  │           Main Content                   │
│          │                                          │
│          │                                          │
│          │                                          │
└──────────┴─────────────────────────────────────────┘
```

**Props**:
| Prop | Type | Description |
|------|------|-------------|
| children | ReactNode | Main content |

**Features**:
- Responsive: Sidebar ẩn trên mobile, hiện menu hamburger
- Sidebar collapsible (thu gọn icon-only)
- Real-time notifications badge

### 1.2. Sidebar
**Path**: `src/components/layout/Sidebar.jsx`

**Menu Items** (dựa theo role):
```javascript
const menuItems = {
  admin: [
    { icon: 'dashboard', label: 'Dashboard', path: '/dashboard' },
    { icon: 'cart', label: 'Bán hàng', path: '/pos' },
    { icon: 'orders', label: 'Đơn hàng', path: '/orders' },
    { icon: 'inventory', label: 'Kho hàng', path: '/inventory' },
    { icon: 'products', label: 'Sản phẩm', path: '/products' },
    { icon: 'users', label: 'Khách hàng', path: '/customers' },
    { icon: 'truck', label: 'Giao vận', path: '/delivery' },
    { icon: 'warranty', label: 'Bảo hành', path: '/warranty' },
    { icon: 'finance', label: 'Tài chính', path: '/finance' },
    { icon: 'reports', label: 'Báo cáo', path: '/reports' },
    { icon: 'employees', label: 'Nhân viên', path: '/employees' },
    { icon: 'settings', label: 'Cài đặt', path: '/settings' },
  ],
  sales: [
    { icon: 'cart', label: 'Bán hàng', path: '/pos' },
    { icon: 'orders', label: 'Đơn hàng', path: '/orders' },
    { icon: 'users', label: 'Khách hàng', path: '/customers' },
    { icon: 'warranty', label: 'Bảo hành', path: '/warranty' },
  ],
  // ... other roles
}
```

### 1.3. Header
**Path**: `src/components/layout/Header.jsx`

```
┌──────────────────────────────────────────────────────┐
│ ☰  Chi nhánh 1 ▼  │  🔍 Search...  │ 🔔 3 │ 👤 Tên ▼ │
└──────────────────────────────────────────────────────┘
```

**Features**:
- Branch selector (nếu user có quyền nhiều CN)
- Global search
- Notifications dropdown
- User menu (Profile, Logout)

---

## 2. Dashboard Components

### 2.1. KPICards
**Path**: `src/components/dashboard/KPICards.jsx`

```
┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐
│ 💰          │ │ 📦          │ │ ⚠️          │ │ 🛠️          │
│ Doanh thu   │ │ Đơn mới     │ │ Hết hàng    │ │ Bảo hành    │
│ 45.5M       │ │ 12          │ │ 5           │ │ 3           │
│ +12% ▲      │ │ +3 ▲        │ │             │ │             │
└─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘
```

**Props**:
| Prop | Type | Description |
|------|------|-------------|
| stats | StatsObject | Dữ liệu thống kê |
| loading | boolean | Loading state |

### 2.2. SalesChart
**Path**: `src/components/dashboard/SalesChart.jsx`

**Type**: Line/Bar chart (sử dụng Chart.js hoặc Recharts)

**Props**:
| Prop | Type | Description |
|------|------|-------------|
| data | Array | Dữ liệu doanh số |
| period | '7d' \| '30d' \| '90d' | Khoảng thời gian |
| type | 'line' \| 'bar' | Loại chart |

### 2.3. LowStockAlert
**Path**: `src/components/dashboard/LowStockAlert.jsx`

**Hiển thị**: Danh sách sản phẩm có `quantity < min_stock`

```
┌──────────────────────────────────────────────────────┐
│ ⚠️ Cảnh báo tồn kho thấp                             │
├──────────────────────────────────────────────────────┤
│ SOFA-DA-001   Sofa Da 3 Chỗ        Còn 1 / Min 3    │
│ BAN-TRA-005   Bàn Trà Mặt Kính     Còn 0 / Min 2    │
└──────────────────────────────────────────────────────┘
```

---

## 3. POS Components

### 3.1. CustomerSearch
**Path**: `src/components/pos/CustomerSearch.jsx`

**Behavior**:
1. User nhập SĐT
2. Debounce 300ms → Call API search
3. Nếu tìm thấy → Hiển thị thông tin + Affiliate info
4. Nếu không thấy → Hiện form tạo mới

**Props**:
| Prop | Type | Description |
|------|------|-------------|
| onSelect | (customer) => void | Callback khi chọn KH |
| onCreateNew | () => void | Callback khi cần tạo mới |

### 3.2. ProductGrid
**Path**: `src/components/pos/ProductGrid.jsx`

```
┌─────────────────────────────────────────────────────┐
│ 🔍 Tìm sản phẩm...  │ Danh mục ▼ │ Sắp xếp ▼       │
├───────────┬───────────┬───────────┬─────────────────┤
│ [Ảnh SP]  │ [Ảnh SP]  │ [Ảnh SP]  │ [Ảnh SP]        │
│ Sofa A    │ Bàn Trà   │ Giường B  │ Tủ Áo           │
│ 25M       │ 5M        │ 18M       │ 12M             │
│ 🟢 5      │ 🟡 CN2    │ 🟢 3      │ 🔴 Hết          │
└───────────┴───────────┴───────────┴─────────────────┘
```

**Props**:
| Prop | Type | Description |
|------|------|-------------|
| onAddToCart | (product, qty) => void | Thêm vào giỏ |
| branchId | UUID | Chi nhánh hiện tại |
| categoryFilter | UUID | Lọc theo danh mục |

**Stock Indicators**:
- 🟢 Xanh: Còn hàng tại CN này
- 🟡 Vàng: Còn hàng CN khác
- 🔴 Đỏ: Hết toàn bộ

### 3.3. Cart
**Path**: `src/components/pos/Cart.jsx`

```
┌──────────────────────────────────────────────────────┐
│ Giỏ hàng (3 sản phẩm)                                │
├──────────────────────────────────────────────────────┤
│ Sofa Da 3 Chỗ                                        │
│ 25,000,000 x 1    [-] [1] [+]    [🗑️]   25,000,000   │
├──────────────────────────────────────────────────────┤
│ Bàn Trà Mặt Kính                                     │
│ 5,000,000 x 2     [-] [2] [+]    [🗑️]   10,000,000   │
├──────────────────────────────────────────────────────┤
│                                      Tạm tính: 35M   │
│ [Mã giảm giá ____] [Áp dụng]         Giảm:     -2M   │
│                                      Tổng:     33M   │
├──────────────────────────────────────────────────────┤
│ [       Tiếp tục - Thông tin giao hàng        ]      │
└──────────────────────────────────────────────────────┘
```

**State Management**: Sử dụng Preact Signals
```javascript
// store/cart.js
import { signal, computed } from '@preact/signals';

export const cartItems = signal([]);
export const couponCode = signal('');
export const discount = signal(0);

export const subtotal = computed(() => 
  cartItems.value.reduce((sum, item) => 
    sum + item.unitPrice * item.quantity, 0)
);

export const total = computed(() => 
  subtotal.value - discount.value
);
```

### 3.4. DeliveryForm
**Path**: `src/components/pos/DeliveryForm.jsx`

**Fields**:
| Field | Type | Validation |
|-------|------|------------|
| address | TextArea | Required |
| district | Select | Required |
| city | Select | Required |
| deliveryDate | DatePicker | >= today + 1 |
| deliveryTime | Select | 08:00-12:00, 13:00-17:00 |
| notes | TextArea | Optional |

### 3.5. PaymentModal
**Path**: `src/components/pos/PaymentModal.jsx`

**Flow**:
```
1. Hiển thị tổng tiền
2. Chọn phương thức: Tiền mặt / CK / Momo / VNPay
3. Nhập số tiền cọc (validate >= 30% nếu đơn > 10M)
4. Nếu CK/Momo: Hiển thị QR Code
5. Xác nhận thanh toán
```

---

## 4. Inventory Components

### 4.1. StockTable
**Path**: `src/components/inventory/StockTable.jsx`

**Columns**:
| Column | Sortable | Filterable |
|--------|----------|------------|
| SKU | ✅ | ✅ |
| Tên SP | ✅ | ✅ |
| Danh mục | ✅ | ✅ |
| Tồn kho | ✅ | - |
| Đang giữ | - | - |
| Khả dụng | ✅ | - |
| Vị trí | - | ✅ |
| Trạng thái | - | ✅ (Low/OK) |

**Features**:
- Highlight đỏ nếu `quantity < min_stock`
- Export Excel
- Bulk actions (chuyển kho)

### 4.2. ReceiveForm
**Path**: `src/components/inventory/ReceiveForm.jsx`

**Flow**:
```
1. Chọn PO từ dropdown
2. Load danh sách items trong PO
3. Với mỗi item:
   - Hiển thị số lượng đặt
   - Input số lượng thực nhận
   - Input vị trí kệ
   - Checkbox/Button nếu có lỗi
4. Submit → Cập nhật inventory + stock_movements
```

### 4.3. BarcodeScanner
**Path**: `src/components/shared/BarcodeScanner.jsx`

**Sử dụng**: QuaggaJS hoặc html5-qrcode

**Props**:
| Prop | Type | Description |
|------|------|-------------|
| onScan | (code) => void | Callback khi quét thành công |
| onError | (error) => void | Callback khi lỗi |
| facingMode | 'environment' \| 'user' | Camera trước/sau |

---

## 5. Delivery Components

### 5.1. DeliveryKanban
**Path**: `src/components/delivery/DeliveryKanban.jsx`

```
┌─────────────┬─────────────┬─────────────┬─────────────┐
│ Chờ lấy    │ Đang giao   │ Đã đến     │ Hoàn thành  │
│ (5)        │ (3)         │ (1)        │ (8)         │
├─────────────┼─────────────┼─────────────┼─────────────┤
│ [Card 1]   │ [Card A]    │ [Card X]   │ [Card Z]    │
│ [Card 2]   │ [Card B]    │            │ [Card Y]    │
│ [Card 3]   │ [Card C]    │            │ ...         │
│ ...        │             │            │             │
└─────────────┴─────────────┴─────────────┴─────────────┘
```

**Features**:
- Drag & drop chuyển trạng thái (Manager only)
- Real-time update
- Filter by date, shipper

### 5.2. DeliveryCard
**Path**: `src/components/delivery/DeliveryCard.jsx`

```
┌──────────────────────────────────────┐
│ SO-2024-0001                    📍   │
│ Nguyễn Văn A - 0901234567           │
│ 123 Nguyễn Huệ, Q1                  │
│ ───────────────────────────────      │
│ Sofa Da (1), Bàn Trà (2)            │
│ 35,000,000 (COD: 20,000,000)        │
│ ───────────────────────────────      │
│ [Bắt đầu giao] [Gọi khách]          │
└──────────────────────────────────────┘
```

### 5.3. SignaturePad
**Path**: `src/components/delivery/SignaturePad.jsx`

**Sử dụng**: signature_pad library

**Props**:
| Prop | Type | Description |
|------|------|-------------|
| onSave | (dataUrl) => void | Callback khi lưu chữ ký |
| width | number | Chiều rộng canvas |
| height | number | Chiều cao canvas |

### 5.4. PhotoCapture
**Path**: `src/components/delivery/PhotoCapture.jsx`

**Features**:
- Mở camera trực tiếp
- Chụp nhiều ảnh
- Preview và xóa ảnh
- Compress trước khi upload
- Offline: Lưu IndexedDB, sync khi có mạng

---

## 6. Shared Components

### 6.1. DataTable
**Path**: `src/components/shared/DataTable.jsx`

**Features**:
- Sorting
- Filtering
- Pagination (server-side)
- Row selection (checkbox)
- Column visibility toggle
- Export to Excel/CSV
- Responsive (horizontal scroll on mobile)

**Props**:
| Prop | Type | Description |
|------|------|-------------|
| columns | ColumnDef[] | Định nghĩa cột |
| data | Array | Dữ liệu |
| loading | boolean | Loading state |
| pagination | PaginationState | Phân trang |
| onRowClick | (row) => void | Click handler |
| selectable | boolean | Cho phép chọn |

### 6.2. SearchInput
**Path**: `src/components/shared/SearchInput.jsx`

**Features**:
- Debounce input (300ms)
- Clear button
- Search icon
- Loading indicator

### 6.3. DateRangePicker
**Path**: `src/components/shared/DateRangePicker.jsx`

**Presets**:
- Hôm nay
- 7 ngày qua
- 30 ngày qua
- Tháng này
- Tháng trước
- Tùy chọn

### 6.4. ConfirmDialog
**Path**: `src/components/shared/ConfirmDialog.jsx`

**Types**:
- `info`: Thông báo (nút OK)
- `confirm`: Xác nhận (nút Cancel + OK)
- `danger`: Cảnh báo nguy hiểm (nút Cancel + Delete màu đỏ)

### 6.5. FileUpload
**Path**: `src/components/shared/FileUpload.jsx`

**Features**:
- Drag & drop
- Multiple files
- Image preview
- Progress bar
- Size limit validation (10MB default)
- Type validation (images, pdf)

**Props**:
| Prop | Type | Description |
|------|------|-------------|
| accept | string | Mime types |
| maxSize | number | Max size in bytes |
| multiple | boolean | Cho phép nhiều file |
| onUpload | (files) => void | Callback |

### 6.6. EmptyState
**Path**: `src/components/shared/EmptyState.jsx`

```
┌──────────────────────────────────┐
│                                  │
│           [Icon/Image]           │
│                                  │
│     Chưa có đơn hàng nào         │
│                                  │
│   [Tạo đơn hàng đầu tiên]        │
│                                  │
└──────────────────────────────────┘
```

---

## 7. Form Components (shadcn/ui)

Sử dụng shadcn/ui components:

| Component | Usage |
|-----------|-------|
| Button | Primary/Secondary/Destructive actions |
| Input | Text input |
| Textarea | Multi-line text |
| Select | Dropdown single select |
| Combobox | Searchable dropdown |
| Checkbox | Boolean input |
| Radio | Single choice |
| Switch | Toggle on/off |
| DatePicker | Date selection |
| Dialog | Modal popup |
| Sheet | Side panel (mobile) |
| Toast | Notifications |
| Alert | Inline messages |
| Badge | Status labels |
| Avatar | User photos |
| Skeleton | Loading placeholder |

---

## 8. Hooks

### 8.1. useAuth
```javascript
const { user, employee, role, isAdmin, signIn, signOut } = useAuth();
```

### 8.2. useRealtime
```javascript
const { data, loading, error } = useRealtime({
  table: 'orders',
  filter: { branch_id: branchId },
  orderBy: { column: 'created_at', ascending: false }
});
```

### 8.3. useInventory
```javascript
const { 
  checkStock,      // (productId, branchId) => quantity
  reserveStock,    // (productId, branchId, qty) => boolean
  releaseStock,    // (productId, branchId, qty) => boolean
} = useInventory();
```

### 8.4. useOfflineSync
```javascript
const { 
  isOnline,
  pendingCount,
  addToQueue,      // (action) => void
  syncNow,         // () => Promise
} = useOfflineSync();
```

### 8.5. usePermission
```javascript
const { 
  canView,         // (resource) => boolean
  canCreate,       // (resource) => boolean
  canUpdate,       // (resource) => boolean
  canDelete,       // (resource) => boolean
} = usePermission();
```

---

## 9. State Management

Sử dụng **Preact Signals** cho reactive state:

```javascript
// store/auth.js
import { signal, computed } from '@preact/signals';

export const currentUser = signal(null);
export const currentEmployee = signal(null);
export const currentBranch = signal(null);

export const isLoggedIn = computed(() => currentUser.value !== null);
export const userRole = computed(() => currentEmployee.value?.role);
export const isAdmin = computed(() => userRole.value === 'admin');
```

```javascript
// store/cart.js
export const cartItems = signal([]);
export const selectedCustomer = signal(null);
export const referralCustomer = signal(null);
export const couponCode = signal('');
export const deliveryInfo = signal({
  address: '',
  date: null,
  time: '',
  notes: ''
});
```

---

## 10. Styling Guidelines

### Color Palette
```css
:root {
  /* Primary */
  --primary: 222.2 47.4% 11.2%;
  --primary-foreground: 210 40% 98%;
  
  /* Status Colors */
  --success: 142.1 76.2% 36.3%;
  --warning: 38 92% 50%;
  --error: 0 84.2% 60.2%;
  
  /* Order Status */
  --status-draft: #9CA3AF;
  --status-pending: #F59E0B;
  --status-approved: #3B82F6;
  --status-picking: #F97316;
  --status-delivering: #8B5CF6;
  --status-completed: #22C55E;
  --status-cancelled: #EF4444;
}
```

### Responsive Breakpoints
```css
/* Mobile First */
/* sm: >= 640px */
/* md: >= 768px */
/* lg: >= 1024px */
/* xl: >= 1280px */
```

### Component Sizing
- Button height: 40px (default), 32px (sm), 48px (lg)
- Input height: 40px
- Table row height: 48px
- Card padding: 16px (mobile), 24px (desktop)
