# Session 14 - Bài tập 1: Giao tiếp giữa 2 người khổng lồ (Grafana + Prometheus)

Dự án thiết lập cụm giám sát và trực quan hóa dữ liệu hoàn chỉnh gồm **Grafana**, **Prometheus** và **Spring Boot Backend (`ecommerce-api`)** bằng Docker Compose.

---

## 🎯 Mục tiêu bài làm

1. **Docker Compose**: Bổ sung service `grafana` mở cổng `3000` với tài khoản `admin/admin`.
2. **Data Source UI Setup**: Mô tả đầy đủ các bước kết nối Grafana với Prometheus qua giao diện Web.
3. **Phân tích Bẫy mạng Docker**: Giải thích lý do bắt buộc sử dụng URL `http://prometheus:9090` thay vì `http://localhost:9090` dựa trên kiến trúc Network Namespace và Docker Embedded DNS.

---

## 🛠️ Cấu hình Docker Compose (`docker-compose.yml`)

```yaml
services:
  ecommerce-api:
    image: my-ecommerce-api:latest
    expose:
      - "8080"

  prometheus:
    image: prom/prometheus:v2.48.0
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus/prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - prometheus_data:/prometheus

  grafana:
    image: grafana/grafana:10.3.3
    container_name: grafana-dashboard
    restart: unless-stopped
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_USER=admin
      - GF_SECURITY_ADMIN_PASSWORD=admin
    volumes:
      - grafana_data:/var/lib/grafana
      - ./grafana/provisioning:/etc/grafana/provisioning:ro
    depends_on:
      - prometheus
```

---

## 🔗 Các bước thêm Prometheus Data Source trong Grafana

1. Truy cập `http://localhost:3000` → Đăng nhập với `admin` / `admin`.
2. Chọn Menu (☰) → **Connections** → **Data sources** → **Add data source**.
3. Chọn **Prometheus**.
4. Tại ô **Prometheus server URL**, nhập: `http://prometheus:9090`.
5. Nhấn **Save & test** → Hiển thị thông báo xanh `Successfully queried the Prometheus API.`.

> **Lưu ý bẫy kỹ thuật:** Phải dùng `http://prometheus:9090` vì `localhost` trong container Grafana trỏ về chính container Grafana chứ không trỏ về container Prometheus. Docker Compose gắn các service vào cùng một mạng bridge và dùng Embedded DNS để phân giải tên service `prometheus` thành IP nội bộ của container Prometheus.

---

## 🖼️ Minh chứng hoàn thành (Proofs)

Các ảnh chụp màn hình minh chứng nằm trong `homework/session_14/exercise_01/`:
1. `docker_compose_grafana_setup_proof.png`: Cấu hình service `grafana` mở port `3000` và khởi chạy thành công.
2. `grafana_prometheus_dns_verification_proof.png`: Kiểm chứng từ container Grafana gọi `http://localhost:9090` bị lỗi, còn `http://prometheus:9090` kết nối thành công.
3. `grafana_datasource_added_success_proof.png`: Xác nhận Data Source Prometheus kết nối thành công qua Grafana API (`status: OK`).

---

## 🚀 Hướng dẫn kiểm thử

```bash
# 1. Khởi chạy toàn bộ stack:
docker compose up -d

# 2. Kiểm tra kết nối DNS từ Grafana sang Prometheus:
docker compose exec grafana wget -qO- http://prometheus:9090/-/healthy

# 3. Kiểm tra Data Source health qua Grafana API:
curl -s -u admin:admin http://localhost:3000/api/datasources/1/health | jq .
```
