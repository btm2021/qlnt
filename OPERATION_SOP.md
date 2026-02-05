TÀI LIỆU VẬN HÀNH CHUẨN (SOP) - HỆ THỐNG NỘI THẤTPhiên bản: 2.0 (Chi tiết nghiệp vụ)Phạm vi: 2 Chi nhánh - Kho tổng - Giao vậnHệ thống mục tiêu: WebApp (React) + SupabasePHẦN 1: SƠ ĐỒ VẬN HÀNH TỔNG THỂ (MASTER FLOW)Trước khi đi vào chi tiết, đây là sơ đồ dòng chảy của hàng hóa và dữ liệu trong cửa hàng nội thất của bạn:[NHÀ CUNG CẤP] 
      ⬇ (Nhập hàng)
[KHO TỔNG/KHO CHI NHÁNH] <===> (Luân chuyển nội bộ)
      ⬇ (Trưng bày/Tồn kho)
[SALES/SHOWROOM] <--- (Khách tham quan & Affiliate giới thiệu)
      ⬇ (Tạo đơn hàng - SO)
[KẾ TOÁN DUYỆT ĐƠN]
      ⬇ (Lệnh xuất kho)
[KHO ĐÓNG GÓI]
      ⬇ (Giao cho Shipper)
[GIAO VẬN & LẮP ĐẶT]
      ⬇ (Nghiệm thu & Chụp ảnh)
[BẢO HÀNH & CSKH] ---> (Vòng lặp mua lại)
PHẦN 2: CHI TIẾT CÁC QUY TRÌNH (SOP)SOP-01: QUY TRÌNH NHẬP HÀNG & QC (INBOUND)Rủi ro cần quản lý: Hàng lỗi từ nhà sản xuất, sai lệch số lượng.Bước 1: Đặt hàng (Purchasing)Người thực hiện: Kế toán kho / Chủ shop.Hành động: 1.  Xem báo cáo "Dự báo hết hàng" (Low Stock Alert).2.  Tạo Purchase Order (PO) trên hệ thống gửi NCC.Dữ liệu (Input): NCC_ID, Ngày_dự_kiến, List_SKU, Giá_nhập.Bước 2: Nhận hàng & Kiểm tra (QC - Quan trọng nhất)Người thực hiện: Thủ kho + 1 Phụ kho.Quy chuẩn QC:Gỗ: Kiểm tra trầy xước góc cạnh, màu sơn, mối mọt.Sofa/Vải: Kiểm tra đường may, vết bẩn, độ đàn hồi nệm.Phụ kiện: Ốc vít, tay nắm phải đủ.Hành động trên App:Quét mã Barcode trên thùng (nếu có) hoặc chọn mã hàng.Nhập số lượng thực tế: Qty_Actual.Nếu hàng lỗi: Chụp ảnh -> Tạo phiếu Return_To_Vendor ngay lập tức.Bước 3: Dán tem & Cất hàng (Put-away)Hành động:In tem nhãn (nếu NCC chưa có): Tên SP + Mã SKU + Giá niêm yết + Mã QR truy xuất.Cất hàng vào vị trí (Bin Location).App Tracking: Quét mã SKU -> Quét mã Vị trí kệ (Ví dụ: WH1-A-02) -> Xác nhận.Kết quả: Kho ghi nhận tồn tăng lên.SOP-02: QUY TRÌNH BÁN HÀNG & AFFILIATE (SALES)Rủi ro cần quản lý: Bán quá tồn kho (Overselling), quên ghi nhận người giới thiệu.Bước 1: Tư vấn & Check tồnNgười thực hiện: Sales.Hành động:Khách hỏi mẫu Sofa A.Sales mở App check: "Mẫu này Kho CN1 hết, Kho CN2 còn 1 cái".Tư vấn: "Bên em còn hàng ở CN2, có thể giao trong chiều nay".Bước 2: Xác định Affiliate (Người giới thiệu)Hành động bắt buộc: Sales hỏi khéo: "Anh/Chị có bạn bè nào từng mua bên em giới thiệu không ạ để em áp mã ưu đãi?"Nhập liệu: Nhập SĐT người giới thiệu vào ô Ref_Code.Logic hệ thống: Nếu SĐT tồn tại trong DB -> Hiện tên người giới thiệu -> Áp dụng giảm giá cho người mua (nếu có) -> Ghi nhận hoa hồng chờ duyệt cho người giới thiệu.Bước 3: Tạo đơn (SO) & Đặt cọcHành động:Tạo đơn hàng: Chọn SP, số lượng.Chọn hình thức thanh toán: Cọc 30% (Tiền mặt/CK).Hẹn lịch giao: Ngày giờ cụ thể.Trạng thái đơn hàng: Pending_Approval (Chờ kế toán/kho xác nhận).SOP-03: QUY TRÌNH XUẤT KHO & GIAO VẬN (LOGISTICS)Rủi ro cần quản lý: Hàng vỡ khi đi đường, khách từ chối nhận, lắp đặt sai kỹ thuật.Bước 1: Duyệt đơn & Soạn hàng (Picking)Người thực hiện: Thủ kho.Hành động:App báo "Có đơn mới cần giao chiều nay".Thủ kho in "Phiếu xuất kho kiêm vận chuyển".Lấy hàng từ kệ -> Kiểm tra lại ngoại quan lần cuối.Đóng gói: Bọc màng PE (chống bụi/nước) + Bọc góc carton.Bước 2: Bàn giao ShipperHành động:Shipper kiểm đếm số lượng kiện.Shipper ký nhận trên App (Handover).Trạng thái đơn: Delivering.Bước 3: Giao hàng & Lắp đặt (Tại nhà khách)Quy trình chuẩn:Gọi khách trước 30p.Vận chuyển sản phẩm vào vị trí lắp đặt.Thực hiện lắp ráp (Khoan tường, ráp chân ghế...).Dọn dẹp vệ sinh khu vực vừa lắp (Vỏ thùng, mạt cưa).Bước 4: Nghiệm thu & POD (Proof of Delivery)BẮT BUỘC TRÊN APP:Shipper chụp ảnh sản phẩm hoàn thiện tại phòng khách.Đưa App cho khách ký xác nhận "Đã nhận đủ và hài lòng".Thu phần tiền còn lại (COD) nếu có.Bấm "Hoàn thành".Hệ thống xử lý:Trừ tồn kho chính thức.Cộng doanh số cho Sales.Cộng hoa hồng vào ví khả dụng cho người giới thiệu (Affiliate).Gửi SMS kích hoạt bảo hành cho khách.SOP-04: QUY TRÌNH BẢO HÀNH & KHIẾU NẠI (AFTER-SALES)Bước 1: Tiếp nhận (Ticket System)Kênh: Hotline, Zalo OA, Website.Hành động: CSKH tạo Ticket sự cố (Kèm ảnh lỗi khách gửi).Phân loại:Lỗi SX (Nệm xẹp, gãy khung): Bảo hành.Lỗi người dùng (Rách da do vật nhọn): Sửa chữa tính phí.Bước 2: Xử lýHành động: Điều phối kỹ thuật viên đến nhà.Tracking: Kỹ thuật check-in -> Sửa chữa/Thay thế -> Chụp ảnh nghiệm thu -> Khách ký.PHẦN 3: QUYỀN HẠN & NHIỆM VỤ (PHÂN QUYỀN TRÊN APP)Để vận hành trơn tru, cần phân quyền (Roles) rõ ràng trên hệ thống WebApp:Vị trí (Role)Chức năng được truy cậpNhiệm vụ hàng ngày (Daily Task)Admin/Chủ ShopFull quyền. Xem Dashboard doanh thu, lợi nhuận, cấu hình hoa hồng Affiliate.Duyệt các khoản chi > 5tr. Xem báo cáo cuối ngày.Cửa hàng trưởngQuản lý nhân viên, Duyệt đơn hàng, Xem doanh số CN mình, Chỉnh sửa giá (trong biên độ cho phép).Kiểm tra trưng bày, Đào tạo Sales, Giải quyết khiếu nại khó.Sales (NVBH)Tạo đơn hàng, Xem tồn kho, Xem khách hàng của mình, Xem hoa hồng cá nhân.Gọi điện chăm sóc khách cũ, Tư vấn khách mới, Post bài MXH.Thủ khoNhập kho, Xuất kho, Điều chuyển kho, In tem nhãn. Không xem được giá nhập/lợi nhuận.Soạn hàng, Kiểm kê kho (Cycle Count), Sắp xếp kho gọn gàng.Kế toánXác nhận thanh toán, Công nợ NCC, Tính lương/thưởng.Đối soát tiền COD từ Shipper, Chốt sổ quỹ tiền mặt.Shipper/Kỹ thuậtXem danh sách đơn giao, Cập nhật trạng thái giao, Upload ảnh nghiệm thu.Giao hàng, Lắp đặt, Thu tiền, Bảo dưỡng xe giao hàng.PHẦN 4: CÁC ĐIỂM TRACKING (DỮ LIỆU) QUAN TRỌNGHệ thống cần ghi lại các "vết" (Logs) sau để bạn quản lý từ xa:Tracking Kho:Stock_Movement_Log: Ghi lại mọi lần tồn kho thay đổi (+/-). Ai làm? Lúc nào? Lý do (Bán hàng, Nhập hàng, Hay Kiểm kê điều chỉnh?). -> Chống thất thoát.Tracking Giá:Price_History: Lịch sử thay đổi giá bán. Tránh việc Sales tự ý sửa giá bán thấp để lấy tiền chênh lệch.Tracking Giao vận:Delivery_Time_Log: Thời gian từ lúc "Nhận đơn" đến lúc "Hoàn thành". -> Đánh giá hiệu suất Shipper.Tracking Affiliate:Referral_Tree: Ai giới thiệu ai? Tổng hoa hồng đã trả là bao nhiêu? -> Đánh giá hiệu quả Marketing truyền miệng.PHẦN 5: ĐỀ XUẤT ĐỔI MỚI & TĂNG DOANH SỐQuy trình "Nuôi dưỡng khách hàng" (Nurturing):Hệ thống tự động nhắc Sales gọi lại khách sau 6 tháng (để bảo dưỡng Sofa da, hoặc gợi ý mua thêm bàn trà mới).Gửi SMS chúc mừng sinh nhật kèm Voucher tự động.Affiliate đa tầng (Cân nhắc):Cho phép cả KTS (Kiến trúc sư) hoặc Thầu xây dựng làm đối tác. Tạo portal riêng cho họ để họ theo dõi hoa hồng khi giới thiệu khách sỉ.QR Code trên sản phẩm:Dán QR Code bảo hành lên gầm ghế/giường. Khách cần bảo hành chỉ cần quét QR -> Ra ngay form yêu cầu -> Không cần tìm lại giấy tờ mua bán cũ.PHẦN 6: YÊU CẦU KỸ THUẬT CHO WEBAPPKhi làm việc với đội Dev (hoặc bạn tự build), cần chú ý:Database: Supabase (PostgreSQL) là lựa chọn tốt. Cần thiết kế bảng Inventory tách biệt với bảng Products để quản lý nhiều chi nhánh (product_id, branch_id, quantity).Offline Mode (Cho App Giao hàng): Đề phòng Shipper đến nhà khách ở chung cư/hầm sóng yếu, App vẫn phải cho phép chụp ảnh và lưu tạm (cache), khi có mạng sẽ sync lên server.Real-time: Tồn kho phải trừ ngay lập tức khi đơn hàng được xác nhận giữ hàng.


BÁO CÁO QUY TRÌNH VẬN HÀNH CHUẨN (SOP)

Dự án: Hệ thống Quản trị Cửa hàng Nội thất

Quy mô: 2 Chi nhánh | 8-10 Nhân sự | >1000 SKUs

Nền tảng kỹ thuật: WebApp (ReactJS) + Supabase (Database)

1. TỔNG QUAN & MỤC TIÊU

Mục tiêu cốt lõi: Chuyển đổi từ quản lý thủ công sang số hóa toàn diện. Kiểm soát chặt chẽ dòng hàng, dòng tiền và hiệu suất nhân viên.

Điểm nhấn: Tích hợp cơ chế Affiliate (Cộng tác viên/Khách giới thiệu) để tăng doanh số tự nhiên.

Cơ cấu nhân sự (8 người):

1 Cửa hàng trưởng (Quản lý chung, duyệt chi).

1 Kế toán kho (Kiểm soát số liệu, đặt hàng).

3 Nhân viên kinh doanh (Sales tại cửa hàng & Online).

1 Thủ kho (Quản lý vật lý, đóng gói).

2 Giao nhận & Lắp đặt (Shipper kiêm kỹ thuật).

2. CHI TIẾT CÁC QUY TRÌNH NGHIỆP VỤ (CORE PROCESSES)

2.1. Quy Trình Nhập Hàng & Quản Lý Kho (Input)

Mục tiêu: Đảm bảo hàng hóa luôn sẵn sàng, chính xác về số lượng và chất lượng.

Bước 1: Lập Kế hoạch & Đặt hàng (PO)

Hành động: Kế toán kho dựa trên báo cáo "Cảnh báo tồn kho" (Min-stock) trên phần mềm để tạo Đơn đặt hàng (Purchase Order).

Dữ liệu ghi nhận: NCC_ID, List_SKU, Số_lượng_đặt, Giá_nhập, Ngày_dự_kiến.

Bước 2: Nhập kho Vật lý & QC (Quality Control)

Hành động: * Hàng về kho -> Thủ kho kiểm đếm số lượng.

Quan trọng: Kiểm tra ngoại quan (rách bao bì, trầy xước, màu sắc gỗ/da). Nội thất rất dễ hỏng khi vận chuyển.

Xử lý ngoại lệ: Nếu hàng lỗi -> Lập biên bản "Hàng lỗi chờ trả" ngay trên App Kho.

Bước 3: Định danh & Sắp xếp (Put-away)

Hành động: * Dán mã Barcode/QR Code lên sản phẩm (nếu chưa có).

Xếp hàng vào vị trí (Kệ A1, Khu Sofa B2...).

Quét mã cập nhật vị trí lên hệ thống.

Tracking: SKU_ID + Location_ID + Quantity_Real.

2.2. Quy Trình Bán Hàng & CRM (Sales)

Mục tiêu: Tối ưu trải nghiệm khách hàng, tăng giá trị đơn hàng, ghi nhận Affiliate.

Bước 1: Tư vấn & Kiểm tồn (Consulting)

Hành động: Sales dùng máy tính bảng (Webapp) show catalog.

Công cụ: Check tồn kho Real-time (Tránh trường hợp chốt đơn nhưng kho hết hàng).

Bước 2: Tạo Đơn Hàng (Sale Order - SO)

Hành động: Nhập thông tin khách hàng (SĐT là Key chính).

Check Affiliate: Hỏi khách "Ai giới thiệu anh/chị?". Nhập SĐT người giới thiệu vào ô Referral_Code. Hệ thống tự động tính hoa hồng cho người giới thiệu.

Upsell: Hệ thống gợi ý mua thêm (Ví dụ: Mua Sofa -> Gợi ý mua thêm Gối tựa/Bàn trà).

Bước 3: Thanh toán & Hẹn giao

Hành động: Thu tiền cọc (tối thiểu 30%) hoặc Full.

Dữ liệu: Ngày_giao_hàng, Địa_chỉ_lắp_đặt, Ghi_chú_đặc_biệt (vào hẻm nhỏ, lên lầu 3...).

2.3. Quy Trình Giao Vận & Lắp Đặt (Logistics)

Mục tiêu: Giao đúng, lắp đẹp, không làm hỏng hàng.

Bước 1: Xuất kho & Đóng gói

Hành động: Lệnh xuất kho từ đơn hàng -> Thủ kho soạn hàng.

Quy chuẩn đóng gói: 3 lớp (Màng co PE -> Carton góc -> Khung gỗ nếu đi tỉnh).

Bước 2: Giao hàng (Delivery App)

Công cụ: App dành cho Nhân viên giao nhận.

Tracking:

Nhân viên bấm "Bắt đầu giao" -> Trạng thái đơn: Delivering.

Đến nơi -> Check-in vị trí.

Bước 3: Lắp đặt & Nghiệm thu

Hành động: Lắp ráp hoàn thiện sản phẩm.

Nghiệm thu: * Chụp ảnh sản phẩm tại nhà khách (Bắt buộc upload lên App).

Khách ký xác nhận trên màn hình điện thoại/phiếu giao.

Kích hoạt bảo hành: Ngay khi hoàn tất đơn hàng, hệ thống gửi SMS/Email bảo hành điện tử cho khách.

2.4. Quy Trình Chăm Sóc Khách Hàng & Affiliate (Post-Sales)

Mục tiêu: Biến khách hàng cũ thành kênh marketing 0 đồng.

Cơ chế Affiliate (Trả thưởng):

Quy tắc: Khách A giới thiệu Khách B mua đơn 10tr. Khách A nhận 5% (500k).

Tracking: Số tiền 500k được cộng vào "Ví hoa hồng" của Khách A trên hệ thống.

Sử dụng: Khách A có thể dùng tiền này mua hàng lần sau hoặc yêu cầu rút tiền mặt (nếu chính sách cho phép).

Quy trình Bảo hành:

Tiếp nhận: Khách báo lỗi qua Zalo/Hotline -> Sales tạo Ticket bảo hành.

Xử lý: Điều phối kỹ thuật đến nhà -> Cập nhật kết quả -> Đóng Ticket.

3. QUẢN TRỊ NHÂN SỰ & CÔNG VIỆC (HRM)

3.1. Phân quyền Hệ thống (Role-based Access Control)

Admin (Chủ shop): Xem tất cả, xóa/sửa dữ liệu nhạy cảm, xem báo cáo lợi nhuận.

Store Manager: Xem báo cáo doanh thu, quản lý nhân viên, duyệt chi phí < 5tr.

Accountant (Kế toán): Nhập kho, xuất hóa đơn, quản lý quỹ.

Sales: Chỉ xem được đơn hàng của mình, xem tồn kho (không xem giá nhập), xem khách hàng của mình.

Shipper: Chỉ xem danh sách đơn cần giao hôm nay.

3.2. Cơ chế Lương & Thưởng (KPI)

Sales: Lương cứng + % Doanh số cá nhân + Thưởng vượt KPI.

Kho/Kế toán: Lương cứng + Thưởng độ chính xác (Không lệch kho).

Lắp đặt: Lương cứng + Phụ cấp xăng xe + Tiền bo (nếu có) + Điểm đánh giá 5 sao từ khách.

3.3. Task Management (Công việc hàng ngày)

Hệ thống tự động sinh ra Checklist mỗi sáng:

Sáng: Vệ sinh showroom, Kiểm tra tồn kho ngẫu nhiên 5 mã, Gọi xác nhận đơn giao.

Chiều: Cập nhật báo cáo ngày, chốt quỹ tiền mặt.

4. QUẢN LÝ TÀI CHÍNH & RỦI RO

4.1. Cấu trúc Chi phí (Cost Center)

Cần theo dõi các đầu mục sau để tính Lãi ròng (Net Profit):

COGS (Giá vốn hàng bán): Giá nhập + Vận chuyển về kho.

OPEX (Chi phí vận hành): Tiền thuê nhà, Điện nước, Lương nhân viên.

Marketing: Ads, Tiền hoa hồng Affiliate (Chi phí này hay bị bỏ quên).

Logistics Outbound: Xăng xe, thuê xe ba gác ngoài (nếu xe nhà full).

Hàng hủy/Bảo hành: Chi phí sửa chữa, đổi trả.

4.2. Quản Trị Rủi Ro & Phương Án

Rủi ro

Mức độ

Phương án phòng ngừa (Hệ thống)

Lệch kho (Mất hàng)

Cao

Kiểm kê định kỳ (Cycle Count) hàng tuần. Quy trách nhiệm đền bù rõ ràng cho Thủ kho.

Hàng hỏng khi giao

Trung bình

Yêu cầu Shipper chụp ảnh hàng trước khi đi và sau khi lắp. Quy trách nhiệm nếu do vận chuyển.

Sales gian lận

Cao

Không cho Sales sửa giá bán. Mọi chiết khấu phải theo Coupon Code trên hệ thống.

Bùng đơn (COD)

Thấp

Yêu cầu cọc tối thiểu 30% với đơn hàng cồng kềnh/đi tỉnh.

5. KIẾN TRÚC DỮ LIỆU CẦN THIẾT (DATABASE SCHEMA)

Để vận hành quy trình trên, Database cần các bảng (Tables) chính sau:

Products: sku, name, category, price_in, price_out, dimensions.

Inventory: product_id, branch_id, quantity, location.

Customers: id, phone (unique), name, rank (Silver/Gold), affiliate_balance.

Orders: id, customer_id, total_amount, status, referral_id (người giới thiệu).

Employees: id, role, salary_base.

Tasks: id, assigned_to, status, due_date.

Affiliate_Transactions: id, source_order_id, beneficiary_id (người nhận tiền), amount.

6. LỘ TRÌNH TRIỂN KHAI (NEXT STEPS)

Tuần 1-2: Chuẩn hóa dữ liệu sản phẩm (Chụp ảnh, đo kích thước, đặt mã SKU thống nhất).

Tuần 3-4: Xây dựng Webapp module Kho & Bán hàng trước.

Tuần 5: Đào tạo nhân viên nhập liệu và bán hàng thử nghiệm.

Tuần 6: Triển khai module Affiliate và Giao vận.