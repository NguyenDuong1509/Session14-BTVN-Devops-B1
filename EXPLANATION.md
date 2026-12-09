# BÁO CÁO PHÂN TÍCH: GIAO TIẾP GIỮA GRAFANA VÀ PROMETHEUS TRONG DOCKER COMPOSE

## 1. Các bước thêm Prometheus làm Data Source trên Grafana UI

Sau khi chạy cụm dịch vụ bằng `docker compose up -d`, thực hiện theo các bước sau:

1. **Truy cập giao diện Grafana:**
   - Mở trình duyệt và vào địa chỉ: `http://localhost:3000` (hoặc `http://<IP_VPS>:3000`).
2. **Đăng nhập:**
   - Nhập tài khoản mặc định: Username `admin` / Password `admin` (có thể bỏ qua hoặc đổi mật khẩu ở màn hình tiếp theo).
3. **Điều hướng đến trang Data Sources:**
   - Nhấn biểu tượng Menu (☰) ở góc trên bên trái.
   - Chọn **Connections** → **Data sources** → Nhấn nút **Add data source** (hoặc **Add new data source**).
4. **Chọn loại Data Source:**
   - Trong danh sách các nguồn dữ liệu, tìm và chọn **Prometheus**.
5. **Cấu hình kết nối (Connection):**
   - Tại ô **Prometheus server URL**, nhập chính xác:
     ```text
     http://prometheus:9090
     ```
   - *(Không dùng `http://localhost:9090`)*
6. **Lưu và kiểm tra kết nối:**
   - Kéo xuống cuối trang, nhấn nút **Save & test**.
   - Nếu thành công, Grafana sẽ hiển thị thông báo màu xanh:
     `Successfully queried the Prometheus API.`

---

## 2. Phân tích Bẫy (The Trap): `http://localhost:9090` vs `http://prometheus:9090`

### Câu hỏi:
URL của Prometheus truyền vào ô Data Source trong Grafana phải là `http://localhost:9090` hay `http://prometheus:9090`? Tại sao?

### Trả lời chính xác:
Bắt buộc phải nhập: **`http://prometheus:9090`**

### Giải thích dựa trên kiến trúc mạng của Docker Compose:

1. **Cô lập Network Namespace của Container:**
   - Trong Docker, mỗi container (`grafana` và `prometheus`) được cấp phát một **Network Namespace** riêng biệt với card mạng ảo (`eth0`) và giao diện loopback (`127.0.0.1` / `localhost`) hoàn toàn tách rời nhau.
   - Khi Grafana chạy ở chế độ mặc định (`Access: Server / proxy`), **chính container Grafana** là bên gửi HTTP request tới URL mà bạn cấu hình.
   - Nếu bạn nhập `http://localhost:9090`, container Grafana sẽ tìm cổng `9090` **bên trong chính bản thân container Grafana** — nơi chỉ có Grafana chạy ở cổng `3000` chứ không có Prometheus! Kết quả sẽ báo lỗi ngay lập tức:
     `dial tcp 127.0.0.1:9090: connect: connection refused`.

2. **Docker Compose Default Network & Embedded DNS Server:**
   - Khi bạn định nghĩa cả hai service `grafana` và `prometheus` trong cùng một file `docker-compose.yml`, Docker Compose tự động tạo một mạng bridge chung (ví dụ: `<project>_default`) và gắn cả hai container vào mạng này.
   - Docker cung cấp sẵn một **Embedded DNS Server** (tại `127.0.0.11`) cho các container trong cùng network.
   - Nhờ đó, container `grafana` có thể gọi trực tiếp container `prometheus` thông qua **tên service** (`prometheus`) thay vì phải nhớ địa chỉ IP động (như `172.22.0.3`).
   - Khi Grafana gọi `http://prometheus:9090`, Docker DNS tự động phân giải `prometheus` → IP nội bộ của container Prometheus → kết nối thành công!

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                   DOCKER COMPOSE DEFAULT NETWORK                        │
│                                                                         │
│   ┌───────────────────────────┐         ┌───────────────────────────┐   │
│   │  Container: grafana       │         │  Container: prometheus    │   │
│   │  localhost:9090 ❌        │         │  Port: 9090               │   │
│   │  (trỏ vào chính grafana)  │         │                           │   │
│   │                           │         │                           │   │
│   │  http://prometheus:9090 ──┼────────►│  Prometheus API /metrics  │   │
│   │  (Docker DNS phân giải) ✅│         └───────────────────────────┘   │
│   └───────────────────────────┘                                         │
└─────────────────────────────────────────────────────────────────────────┘
```
