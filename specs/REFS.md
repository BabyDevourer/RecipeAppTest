\#\#\# 📘 Học phần 1: Nhập môn Lập trình & Swift Cơ bản  
*\*Nền tảng về ngôn ngữ lập trình Swift.\**

\*  **\*\*Biến & Hằng số:\*\*** Dùng \`var\` (thay đổi được) và \`let\` (không thay đổi được).  
\*  **\*\*Kiểu dữ liệu:\*\*** \`Int\` (số nguyên), \`Double\`/\`Float\` (số thực), \`Bool\` (đúng/sai), \`String\` (chuỗi văn bản). Swift có khả năng tự suy luận kiểu (Type Inference).  
\*  **\*\*Toán tử:\*\*** Số học (\`+\`, \`-\`, \`\*\`, \`/\`, \`%\`), So sánh (\`==\`, \`\!=\`, \`\>\`, \`\<\`), Logic (\`&&\` \- AND, \`||\` \- OR, \`\!\` \- NOT).  
\*  **\*\*Xử lý chuỗi:\*\*** Nối chuỗi bằng dấu \`+\`, nội suy chuỗi bằng \`\\(tên\_biến)\`.  
\*  **\*\*Luồng điều khiển (Rẽ nhánh):\*\*** Sử dụng \`if \- else if \- else\` và \`switch \- case\` (xử lý nhiều trường hợp, bắt buộc có \`default\`).  
\*  **\*\*Vòng lặp:\*\*** \`for-in\` (kết hợp với dải số \`...\` hoặc \`..\<\`), \`while\`, \`repeat-while\`, lệnh \`break\` và \`continue\`.  
\*  **\*\*Optionals (\`?\`):\*\*** Kiểu dữ liệu có thể chứa giá trị hoặc không có gì (\`nil\`). Sử dụng \`if let\` để "giải nén" (unwrap) Optional một cách an toàn.  
\*  **\*\*Hàm (Functions):\*\*** Dùng từ khóa \`func\` để gộp code. Có thể có tham số truyền vào và giá trị trả về (\`-\>\`).

\---

\#\#\# 📗 Học phần 2: SwiftUI Sơ Khai & Ứng dụng Swift Cơ bản  
*\*Làm quen với giao diện người dùng (UI) bằng SwiftUI.\**

\*  **\*\*Views cơ bản:\*\*** \`Text\` (chữ), \`Image\` (hình ảnh từ Assets).  
\*  **\*\*Modifiers (Tùy chỉnh):\*\*** Thay đổi giao diện View (VD: \`.font()\`, \`.foregroundColor()\`, \`.padding()\`, \`.background()\`, \`.cornerRadius()\`, \`.resizable()\`, \`.scaledToFit()\`).  
\*  **\*\*Bố cục (Layout):\*\***  
   \*  \`VStack\`: Sắp xếp dọc.  
   \*  \`HStack\`: Sắp xếp ngang.  
   \*  \`ZStack\`: Xếp chồng lên nhau.  
   \*  \`Spacer()\`: Đẩy các View ra xa nhau.  
\*  **\*\*Tương tác:\*\*** Sử dụng \`Button(action:label:)\` để tạo nút bấm và viết code xử lý sự kiện.  
\*  **\*\*Quản lý trạng thái (\`@State\`):\*\*** Là "trái tim" của UI động. Khi biến \`@State\` thay đổi giá trị, SwiftUI sẽ tự động vẽ lại (update) màn hình. Có thể kết hợp với lệnh \`if\` trong \`body\` để ẩn/hiện View.  
\*  **\*\*Tối ưu code:\*\*** Tách giao diện thành các Custom View nhỏ để dễ quản lý và tái sử dụng.

\---

\#\#\# 📙 Học phần 3: Swift Collections/Loops & SwiftUI Lists  
*\*Xử lý danh sách dữ liệu và hiển thị lên UI.\**

\*  **\*\*Mảng (Array):\*\*** Khai báo \`\[\]\`, thêm (\`.append\`, \`.insert\`), xóa (\`.remove\`), đếm (\`.count\`).  
\*  **\*\*Dictionary:\*\*** Lưu trữ theo cặp \`\[Key: Value\]\`.  
\*  **\*\*Struct & Identifiable:\*\***  
   \*  \`struct\`: Tự định nghĩa kiểu dữ liệu riêng (VD: thông tin Liên hệ gồm tên, sđt, ảnh...).  
   \*  \`Identifiable\`: Protocol bắt buộc Struct phải có một thuộc tính \`id\` (thường dùng \`UUID()\`) để SwiftUI phân biệt các phần tử.  
\*  **\*\*SwiftUI List & ForEach:\*\***  
   \*  \`List\`: Tạo danh sách cuộn.  
   \*  \`ForEach\`: Duyệt qua mảng (Array) để tự động tạo ra nhiều dòng (Row View) trên UI.

\---

\#\#\# 📕 Học phần 4: Swift Functions/Optionals & SwiftUI Forms/State  
*\*Nâng cao về Swift và các form nhập liệu.\**

\*  **\*\*Hàm nâng cao:\*\*** Tên tham số bên ngoài/bên trong, bỏ qua tên tham số (\`\_\`), giá trị tham số mặc định.  
\*  **\*\*Optional nâng cao:\*\***  
   \*  \`guard let\`: Kiểm tra điều kiện, nếu sai thì thoát hàm ngay (\`return\`), giúp code không bị lồng nhau quá sâu.  
   \*  Toán tử \`??\` (Nil-Coalescing): Cung cấp giá trị mặc định nếu Optional bị \`nil\`.  
\*  **\*\*Struct nâng cao:\*\*** Viết hàm (methods) bên trong struct, \`mutating func\` (hàm làm thay đổi thuộc tính của struct), custom \`init\`.  
\*  **\*\*Form & Input:\*\***  
   \*  \`Form\`, \`Section\`: Bố cục form nhập liệu theo chuẩn iOS.  
   \*  \`TextField\`: Khung nhập chữ (kết hợp binding \`$biến\_state\`).  
   \*  \`DatePicker\`, \`Picker\`: Chọn ngày giờ, chọn giá trị từ danh sách.  
\*  **\*\*Binding (\`$\`):\*\*** Liên kết 2 chiều giữa dữ liệu và giao diện nhập liệu.

\---

\#\#\# 📓 Học phần 5: SwiftUI Navigation, State Nâng cao & MVVM (Cơ bản)  
*\*Chuyển màn hình và Kiến trúc luồng dữ liệu chuyên nghiệp.\**

\*  **\*\*Điều hướng (Navigation):\*\*** \`NavigationStack\`, điều hướng sang màn hình chi tiết bằng \`NavigationLink\`, chỉnh tiêu đề bằng \`.navigationTitle()\`.  
\*  **\*\*Popup / Cảnh báo:\*\*** \`.sheet(isPresented:)\` (mở màn hình lướt lên), \`.alert()\` (hộp thoại cảnh báo).  
\*  **\*\*List động:\*\*** Chức năng vuốt để xóa (\`.onDelete\`).  
\*  **\*\*Chia sẻ dữ liệu giữa các View (\`@Binding\`):\*\*** View con thay đổi được biến \`@State\` của View cha.  
\*  **\*\*Kiến trúc MVVM (Model \- View \- ViewModel):\*\***  
   \*  Tách biệt logic xử lý dữ liệu ra khỏi UI.  
   \*  \`ObservableObject\`: Protocol cho class ViewModel.  
   \*  \`@Published\`: Đánh dấu biến trong ViewModel, hễ đổi là UI cập nhật.  
   \*  \`@StateObject\`: Dùng để *\*khởi tạo\** và giữ ViewModel trong View chính.  
   \*  \`@ObservedObject\`: Dùng để *\*nhận\** ViewModel được truyền từ View cha sang View con.

\---

\#\#\# 🛠 Học phần 6: Xcode, Debugging & Luyện thi  
*\*Công cụ và kỹ năng tìm diệt lỗi.\**

\*  **\*\*Khám phá Xcode:\*\*** Các thanh Navigator, Inspector, Documentations, Quick Help.  
\*  **\*\*Debugging (Sửa lỗi):\*\***  
   \*  Đặt **\*\*Breakpoints\*\*** (điểm dừng) để dừng code khi đang chạy.  
   \*  Chạy từng dòng code (Step Over/Into/Out).  
   \*  Xem cấu trúc UI 3D bằng **\*\*Debug View Hierarchy\*\***.  
   \*  In log ra console bằng \`print()\` hoặc thư viện \`OSLog\`.

\---

\#\#\# 🚀 Học phần 7: Data Persistence & Networking Cơ bản  
*\*Làm cho App "sống động" (lưu dữ liệu và lấy dữ liệu từ Internet).\**

**\*\*1. Lưu trữ dữ liệu (Data Persistence):\*\***  
\*  **\*\*\`UserDefaults\` & \`@AppStorage\`:\*\*** Dùng như "cuốn sổ tay nhỏ" để lưu cài đặt, điểm số, chuỗi ngắn... \`@AppStorage\` giúp tích hợp thẳng vào UI của SwiftUI.  
\*  **\*\*\`FileManager\`:\*\*** Lưu dữ liệu lớn/phức tạp thành các tệp tin (files) vào thư mục \`Documents\` của máy.  
\*  **\*\*\`Codable\` (Encode/Decode):\*\*** "Giấy phép thông hành" để biến các đối tượng Swift (\`struct\`/\`class\`) thành dữ liệu văn bản \`JSON\` (dùng \`JSONEncoder\`) để lưu trữ, hoặc ngược lại dịch từ \`JSON\` về Swift (dùng \`JSONDecoder\`).

**\*\*2. Giao tiếp mạng (Networking):\*\***  
\*  **\*\*URL & API:\*\*** App đóng vai "Client" tạo \`URL\` (địa chỉ mạng) để gửi yêu cầu đến "Server" qua các API (REST API \- GET).  
\*  **\*\*Xử lý Bất đồng bộ (Async/Await):\*\***  
   \*  Tải mạng mất thời gian nên phải dùng \`async\` (hàm có thể tạm dừng) và \`await\` (chờ đợi tải xong) để App không bị "đơ".  
   \*  Kết hợp \`throws\` và khối \`do \- catch\` để "bắt" các lỗi rớt mạng, sai URL...  
\*  **\*\*Công cụ \`URLSession\`:\*\***  
   \*  Dùng \`try await URLSession.shared.data(from: url)\` để kéo dữ liệu (\`Data\`) và phản hồi (\`URLResponse\`) về.  
   \*  Kiểm tra \`statusCode\` của \`HTTPURLResponse\` (mã \`200...299\` là thành công).  
\*  **\*\*Tích hợp vào SwiftUI & ViewModel:\*\***  
   \*  Dùng môi trường \`Task { ... }\` (khi nhấn nút) hoặc \`.task { ... }\` (khi mở màn hình) để gọi hàm \`async\`.  
   \*  ViewModel sẽ quản lý luồng: Bật \`isLoading\` \-\> Gọi API \-\> Dùng \`JSONDecoder\` dịch Data thành Struct \-\> Tắt \`isLoading\` \-\> Gán vào biến \`@Published\` để UI hiển thị.

\---  
*\*Tóm lại: Đến hết Học phần 7, bạn đã có khả năng xây dựng một ứng dụng hoàn chỉnh từ việc thiết kế UI, quản lý luồng dữ liệu (MVVM), lưu trữ dữ liệu offline (Codable, UserDefaults, FileManager) cho đến việc kết nối Internet để kéo dữ liệu thực tế (API, JSON, async/await).\**  
