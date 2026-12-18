#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="334"
SKILL_SLUG="reb-boq-cost-estimation-norm"
REPO_URL="https://github.com/vbc-official/reb-boq-cost-estimation-norm.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Bộ bản vẽ thiết kế thi công" "Bản vẽ kiến trúc, kết cấu, MEP và chỉ dẫn kỹ thuật (Technical Specification) có ghi rõ chủng loại vật liệu, mác bê tông, chủng loại thép."
  printf '  - %s: %s\n' "Mục đích lập dự toán" "Dự toán theo định mức nhà nước (vốn đầu tư công) hay dự toán theo giá thị trường/đơn giá tổng hợp (vốn tư nhân)."
  printf '  - %s: %s\n' "Địa điểm và điều kiện thi công" "Tỉnh/thành phố xây dựng (để áp bảng giá nhân công, ca máy, cước vận chuyển), điều kiện mặt bằng chật hẹp hay thi công ban đêm."
  printf '  - %s: %s\n' "Báo giá vật tư, thiết bị đầu vào" "Công bố giá vật liệu liên sở địa phương và báo giá nhà cung cấp cho các vật tư đặc thù không có trong thông báo giá."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng tiên lượng khối lượng (BOQ) chi tiết có bảng diễn giải công thức đo bóc."
  printf '%s\n' "2. [ ] Bảng phân tích vật tư, đơn giá chi tiết và tổng hợp dự toán chi phí xây dựng."
  printf '%s\n' "3. [ ] Bảng so sánh suất vốn đầu tư/m2 sàn với chuẩn tham chiếu cùng loại công trình."
  printf '%s\n' "4. [ ] Danh mục các giả định kỹ thuật và hạng mục tạm tính (Provisional Sums) cần làm rõ."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Phân chia cấu trúc WBS và danh mục công việc (BOQ Structure)"
  printf '   - %s\n' "Chia công trình theo trình tự thi công chuẩn: Phần ngầm (cọc, đào đất, móng, hầm) -> Phần thân (cột, dầm, sàn, xây trát) -> Hoàn thiện (ốp lát, sơn bả, cửa, trần) -> Hệ thống MEP -> Hạ tầng ngoài nhà."
  printf '   - %s\n' "Đặt mã hiệu công tác rõ ràng (theo mã định mức Thông tư 12/2021 hoặc mã WBS nội bộ) kèm đơn vị tính chuẩn (m3, m2, md, tấn, bộ)."
  printf '%s\n' "2. Đo bóc tiên lượng khối lượng theo quy tắc Thông tư 13/2021/TT-BXD"
  printf '   - %s\n' "Thực hiện bóc tách có diễn giải công thức rõ ràng theo từng trục, tầng (Ví dụ: Dài x Rộng x Cao - Phần giao nhau/lỗ mở) để dễ kiểm tra chéo."
  printf '   - %s\n' "Áp dụng đúng quy tắc trừ phần giao nhau giữa cột, dầm, sàn và trừ lỗ mở cửa trên tường xây theo quy định."
  printf '%s\n' "3. Xác định đơn giá chi tiết (Vật liệu + Nhân công + Máy thi công)"
  printf '   - %s\n' "Chiết tính đơn giá cho từng mã công việc dựa trên định mức hao phí (VL, NC, MTC) nhân với giá vật tư tại thời điểm lập, đơn giá nhân công và giá ca máy địa phương."
  printf '   - %s\n' "Với dự án tư nhân, kết hợp báo giá thực tế từ các thầu phụ/nhà cung cấp cho các hạng mục đặc thù (nhôm kính, thang máy, điều hòa, PCCC)."
  printf '%s\n' "4. Tổng hợp chi phí gián tiếp, thu nhập chịu thuế tính trước và VAT"
  printf '   - %s\n' "Tính Chi phí trực tiếp (T = VL + NC + M), sau đó cộng Chi phí gián tiếp (Chi phí chung, lán trại nhà tạm, chi phí một số công việc không xác định được khối lượng từ thiết kế)."
  printf '   - %s\n' "Cộng Thu nhập chịu thuế tính trước (tỷ lệ % theo loại công trình tại Thông tư 11/2021/TT-BXD) và Thuế GTGT theo quy định hiện hành."
  printf '%s\n' "5. Kiểm tra chéo (Sanity Check) và lập bảng tổng hợp dự toán"
  printf '   - %s\n' "So sánh suất chi phí/m2 sàn xây dựng với các công trình tương tự để phát hiện lỗi sai đơn vị tính hoặc bỏ sót hạng mục."
  printf '   - %s\n' "Tách riêng các hạng mục có giá trị lớn (chiếm 80% giá trị như thép, bê tông, MEP, hoàn thiện) để kiểm tra lại khối lượng và báo giá."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Giá trị dự toán gói thầu xây dựng (Gxd) = (T + GT + TL) x (1 + VAT), trong đó T = Chi phí trực tiếp, GT = Chi phí gián tiếp, TL = Thu nhập chịu thuế tính trước."
  printf '  * %s\n' "Chi phí nhà tạm để ở và điều hành thi công: thường tính 1,1% (công trình thông thường) hoặc 2,2% (công trình theo tuyến) trên Chi phí trực tiếp (theo Thông tư 11/2021/TT-BXD)."
  printf '  * %s\n' "Quy tắc Pareto 80/20 trong kiểm soát BOQ: Tập trung kiểm tra kỹ 20% đầu mục công việc chiếm 80% tổng giá trị gói thầu (bê tông, cốt thép, cốp pha, tường xây, thiết bị MEP chính)."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
