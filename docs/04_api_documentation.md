# API Endpoints Documentation

## Base URL
```
https://[supabase-project].supabase.co
```

## Authentication
All endpoints require Bearer token from Supabase Auth:
```
Authorization: Bearer <access_token>
```

---

## 1. Auth Endpoints

### POST `/auth/v1/token?grant_type=password`
**Login**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```
**Response**:
```json
{
  "access_token": "eyJ...",
  "refresh_token": "...",
  "user": { "id": "uuid", "email": "..." }
}
```

### POST `/auth/v1/logout`
**Logout** - Invalidate current session

### POST `/auth/v1/recover`
**Forgot Password**
```json
{
  "email": "user@example.com"
}
```

---

## 2. Products API

### GET `/rest/v1/products`
**List products with pagination**
```
?select=*,category:categories(name)
&is_active=eq.true
&order=name.asc
&limit=20
&offset=0
```

### GET `/rest/v1/products?id=eq.{uuid}`
**Get single product**

### POST `/rest/v1/products`
**Create product** (Admin, Manager, Accountant only)
```json
{
  "sku": "SOFA-DA-001",
  "name": "Sofa Da Cao Cấp 3 Chỗ",
  "category_id": "uuid",
  "price_in": 15000000,
  "price_out": 25000000,
  "min_stock": 2,
  "dimensions": {"length": 200, "width": 90, "height": 85},
  "warranty_months": 24
}
```

### PATCH `/rest/v1/products?id=eq.{uuid}`
**Update product**

### DELETE `/rest/v1/products?id=eq.{uuid}`
**Soft delete** - Set `is_active=false`

---

## 3. Inventory API

### GET `/rest/v1/inventory`
**Get inventory with product info**
```
?select=*,product:products(sku,name,min_stock),branch:branches(name)
&branch_id=eq.{uuid}
```

### GET `/rest/v1/inventory?quantity=lt.5`
**Low stock alert**

### GET `/rest/v1/rpc/get_available_stock`
**Check available stock (quantity - reserved)**
```json
{
  "p_product_id": "uuid",
  "p_branch_id": "uuid"
}
```

### POST `/rest/v1/rpc/receive_stock`
**Receive stock from PO** (Warehouse only)
```json
{
  "p_po_id": "uuid",
  "p_items": [
    {"product_id": "uuid", "quantity": 10, "location": "WH1-A-02"}
  ]
}
```

### POST `/rest/v1/rpc/transfer_stock`
**Transfer between warehouses**
```json
{
  "p_from_branch": "uuid",
  "p_to_branch": "uuid",
  "p_items": [
    {"product_id": "uuid", "quantity": 5}
  ]
}
```

### POST `/rest/v1/rpc/adjust_stock`
**Cycle count adjustment** (Manager approval required)
```json
{
  "p_product_id": "uuid",
  "p_branch_id": "uuid",
  "p_actual_quantity": 18,
  "p_reason": "Kiểm kê điều chỉnh"
}
```

---

## 4. Customers API

### GET `/rest/v1/customers`
**List customers**
```
?select=*
&order=created_at.desc
&phone=ilike.*0901*
```

### GET `/rest/v1/customers?phone=eq.{phone}`
**Find by phone** (Primary key lookup)

### GET `/rest/v1/rpc/get_customer_with_referrer`
**Get customer with referrer info**
```json
{
  "p_phone": "0901234567"
}
```

### POST `/rest/v1/customers`
**Create customer**
```json
{
  "phone": "0901234567",
  "name": "Nguyễn Văn A",
  "address": "123 Nguyễn Huệ, Q1",
  "district": "Quận 1",
  "city": "TP.HCM",
  "referred_by": "uuid-of-referrer-if-any"
}
```

### GET `/rest/v1/rpc/get_affiliate_stats`
**Get affiliate statistics for customer**
```json
{
  "p_customer_id": "uuid"
}
```
**Response**:
```json
{
  "total_referrals": 5,
  "total_commission": 2500000,
  "available_balance": 1500000,
  "pending_commission": 500000
}
```

---

## 5. Orders API

### GET `/rest/v1/orders`
**List orders with filters**
```
?select=*,customer:customers(phone,name),sales:employees!sales_id(name)
&status=eq.pending_approval
&branch_id=eq.{uuid}
&order=created_at.desc
```

### GET `/rest/v1/orders?id=eq.{uuid}`
**Get order with items**
```
?select=*,items:order_items(*,product:products(sku,name,images))
```

### POST `/rest/v1/rpc/create_order`
**Create order (Sales)**
```json
{
  "p_customer_id": "uuid",
  "p_branch_id": "uuid",
  "p_referral_phone": "0909876543",
  "p_items": [
    {"product_id": "uuid", "quantity": 2, "unit_price": 25000000}
  ],
  "p_delivery_address": "456 Lê Lợi, Q3",
  "p_delivery_date": "2024-02-15",
  "p_delivery_time": "08:00-12:00",
  "p_delivery_notes": "Gọi trước 30p",
  "p_coupon_code": "LUNAR2024"
}
```
**Response**:
```json
{
  "order_id": "uuid",
  "code": "SO-2024-0001",
  "total_amount": 50000000,
  "discount_amount": 2500000
}
```

### PATCH `/rest/v1/orders?id=eq.{uuid}`
**Update order status**
```json
{
  "status": "approved"
}
```

### POST `/rest/v1/rpc/approve_order`
**Approve order (Manager/Admin)**
```json
{
  "p_order_id": "uuid"
}
```
- Validates stock availability
- Reserves inventory
- Updates status to `approved`

### POST `/rest/v1/rpc/cancel_order`
**Cancel order**
```json
{
  "p_order_id": "uuid",
  "p_reason": "Khách đổi ý"
}
```
- Releases reserved inventory
- Updates status to `cancelled`

---

## 6. Payments API

### POST `/rest/v1/payments`
**Record payment**
```json
{
  "order_id": "uuid",
  "type": "deposit",
  "method": "transfer",
  "amount": 15000000,
  "reference": "VCB123456789"
}
```

### GET `/rest/v1/payments?order_id=eq.{uuid}`
**Get payments for order**

### POST `/rest/v1/rpc/confirm_cod_collection`
**Confirm COD from shipper** (Accountant)
```json
{
  "p_delivery_log_id": "uuid",
  "p_amount": 35000000
}
```

---

## 7. Delivery API

### GET `/rest/v1/delivery_logs`
**List deliveries for shipper**
```
?select=*,order:orders(code,delivery_address,total_amount)
&shipper_id=eq.{uuid}
&created_at=gte.{today}
```

### POST `/rest/v1/rpc/assign_delivery`
**Assign shipper to order** (Manager)
```json
{
  "p_order_id": "uuid",
  "p_shipper_id": "uuid"
}
```

### POST `/rest/v1/rpc/start_delivery`
**Shipper starts delivery**
```json
{
  "p_order_id": "uuid"
}
```

### POST `/rest/v1/rpc/checkin_delivery`
**Shipper arrives at location**
```json
{
  "p_order_id": "uuid",
  "p_latitude": 10.762622,
  "p_longitude": 106.660172
}
```

### POST `/rest/v1/rpc/complete_delivery`
**Complete delivery with POD**
```json
{
  "p_order_id": "uuid",
  "p_photo_before": ["https://..."],
  "p_photo_after": ["https://..."],
  "p_signature_url": "https://...",
  "p_cod_amount": 35000000,
  "p_notes": "Khách hài lòng"
}
```
- Updates order status to `delivered`
- Triggers inventory deduction
- Triggers affiliate commission calculation
- Sends SMS to customer

---

## 8. Warranty API

### GET `/rest/v1/warranty_tickets`
**List tickets**
```
?select=*,customer:customers(phone,name),product:products(name)
&status=neq.closed
```

### POST `/rest/v1/warranty_tickets`
**Create ticket**
```json
{
  "order_id": "uuid",
  "customer_id": "uuid",
  "product_id": "uuid",
  "type": "warranty",
  "description": "Nệm bị xẹp góc trái",
  "photos": ["https://..."]
}
```

### PATCH `/rest/v1/warranty_tickets?id=eq.{uuid}`
**Update ticket**
```json
{
  "status": "resolved",
  "resolution": "Đã thay thế nệm mới",
  "cost": 0
}
```

---

## 9. Reports API (RPC Functions)

### POST `/rest/v1/rpc/report_sales_summary`
**Sales summary report**
```json
{
  "p_from_date": "2024-01-01",
  "p_to_date": "2024-01-31",
  "p_branch_id": "uuid",
  "p_group_by": "day"
}
```

### POST `/rest/v1/rpc/report_top_products`
**Top selling products**
```json
{
  "p_from_date": "2024-01-01",
  "p_to_date": "2024-01-31",
  "p_limit": 10
}
```

### POST `/rest/v1/rpc/report_inventory_value`
**Inventory value by branch**
```json
{
  "p_branch_id": "uuid"
}
```

### POST `/rest/v1/rpc/report_sales_performance`
**Sales staff performance**
```json
{
  "p_from_date": "2024-01-01",
  "p_to_date": "2024-01-31"
}
```

### POST `/rest/v1/rpc/report_affiliate_summary`
**Affiliate program summary**
```json
{
  "p_from_date": "2024-01-01",
  "p_to_date": "2024-01-31"
}
```

---

## 10. Real-time Subscriptions

### Orders Channel
```javascript
supabase
  .channel('orders')
  .on('postgres_changes', 
    { event: '*', schema: 'public', table: 'orders' },
    (payload) => { /* handle change */ }
  )
  .subscribe()
```

### Inventory Channel
```javascript
supabase
  .channel('inventory')
  .on('postgres_changes',
    { event: 'UPDATE', schema: 'public', table: 'inventory' },
    (payload) => { /* update UI */ }
  )
  .subscribe()
```

### Delivery Updates Channel
```javascript
supabase
  .channel('delivery')
  .on('postgres_changes',
    { event: 'INSERT', schema: 'public', table: 'delivery_logs' },
    (payload) => { /* show notification */ }
  )
  .subscribe()
```

---

## Error Codes

| Code | Message | Description |
|------|---------|-------------|
| 400 | Invalid input | Request body validation failed |
| 401 | Unauthorized | Invalid or missing token |
| 403 | Forbidden | Insufficient permissions (RLS) |
| 404 | Not found | Resource doesn't exist |
| 409 | Conflict | Duplicate key or constraint violation |
| 422 | Business rule violation | e.g., Insufficient stock |
| 500 | Server error | Internal error |

## Rate Limits

| Tier | Requests/min |
|------|-------------|
| Anonymous | 100 |
| Authenticated | 1000 |
| Service Role | Unlimited |
