# MCP: Model Context Protocol

This document outlines the Model Context Protocol (MCP) configuration for this project. MCP allows our AI tools to interact with local development environments, documentation, and external data services.

## Current MCP Servers

The following servers are configured in `mcp-origin.json`:

### 1. Xcode Development
- **XcodeBuildMCP**: Provides capabilities to run builds, tests, and interact with the Xcode build system.
- **xcode-native**: Uses `xcrun mcpbridge` for native Xcode integration.

### 2. Documentation & Research
- **apple-docs**: Powered by `@kimsungwhee/apple-docs-mcp`.
- **context7**: Powered by `@upstash/context7-mcp`.

### 3. Swift Development
- **swift-mcp**: Specialized MCP server for Swift language features and code analysis.
- **swift-patterns**: Powered by `swift-patterns-mcp@latest`, providing architectural pattern suggestions and best practices for Apple platforms.

---

## ## Cách thiết lập (Setup Instructions)

### ### Cách 1 - Store
4. Tìm tên MCP muốn cài -> nhấn **Install**

### ### Cách 2 - Chỉnh file 'mcp_origin.json'
1. Trong MCP Store, chọn **Manage MCP Servers**.
2. Nhấp **View raw config**.
3. Chỉnh sửa file JSON với cấu hình servers tương ứng.

> [!WARNING]
> ⚠️ **Quan trọng:** Antigravity **không hỗ trợ** `${workspaceFolder}`. Bạn phải dùng đường dẫn tuyệt đối (**absolute path**) trong mọi cấu hình.

---

## ## Danh sách Công cụ (Tool List)

Dưới đây là các công cụ khả dụng từ các server MCP đã cài đặt:

### Xcode Native / XcodeBuild Tools
3. **session_set_defaults**: Thiết lập các giá trị mặc định cho phiên làm việc.
4. **session_clear_defaults**: Xóa các thiết lập mặc định.
5. **list_sims**: Liệt kê danh sách các iOS simulator có sẵn.
6. **boot_sim**: Khởi động iOS simulator.
7. **open_sim**: Mở ứng dụng Simulator.app.
8. **build_sim**: Biên dịch ứng dụng cho simulator (compile-only).
9. **build_run_sim**: Biên dịch, cài đặt và chạy ứng dụng trên simulator. (Được khuyến nghị dùng khi đã thiết lập defaults).
10. **test_sim**: Chạy unit tests trên simulator.
11. **get_sim_app_path**: Lấy đường dấn đến file .app đã biên dịch.
12. **install_app_sim**: Cài đặt file .app vào simulator.

### Documentation Tools
- **search_docs**: Tìm kiếm tài liệu Apple developer.
- **get_doc_content**: Trích xuất nội dung từ một trang tài liệu cụ thể.

### Context Tools
- **query_context**: Truy vấn thông tin từ bộ nhớ context dài hạn (Upstash).
