#!/usr/bin/env bash
# ==============================================================================
# Script: verify-grafana-prometheus.sh
# Mục đích: Kiểm tra kết nối Docker DNS giữa Grafana và Prometheus
# ==============================================================================

set -e

GRAFANA_URL="http://localhost:3000"

echo "=================================================================="
echo " [BƯỚC 1] Kiểm tra trạng thái container Grafana & Prometheus      "
echo "=================================================================="
docker compose ps

echo ""
echo "=================================================================="
echo " [BƯỚC 2] Kiểm tra phân giải DNS 'prometheus' từ container Grafana "
echo "=================================================================="
if docker compose exec -T grafana wget -q -O - http://prometheus:9090/-/healthy | grep -q "Healthy"; then
    echo "  [PASS] Container Grafana kết nối thành công tới http://prometheus:9090"
else
    echo "  [FAIL] Không thể kết nối từ Grafana tới http://prometheus:9090"
    exit 1
fi

echo ""
echo "=================================================================="
echo " [BƯỚC 3] Kiểm tra Grafana API & Prometheus Data Source           "
echo "=================================================================="
if curl -s -f -u admin:admin "${GRAFANA_URL}/api/health" | grep -q "ok"; then
    echo "  [PASS] Grafana Web UI đang hoạt động tại ${GRAFANA_URL}"
    curl -s -u admin:admin "${GRAFANA_URL}/api/datasources" | jq '.[] | {name, type, url}'
else
    echo "  [FAIL] Grafana chưa sẵn sàng"
    exit 1
fi

echo ""
echo "Kiểm tra hoàn tất!"
