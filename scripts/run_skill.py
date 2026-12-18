#!/usr/bin/env python3
"""Python runner and input validator for reb-boq-cost-estimation-norm."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "334",
  "slug": "reb-boq-cost-estimation-norm",
  "title": "Lập Bảng tiên lượng khối lượng (BOQ) và dự toán chi phí xây dựng",
  "description": "Hướng dẫn bóc tách khối lượng (BOQ) từ bản vẽ thiết kế và lập dự toán chi phí xây dựng chi tiết theo định mức nhà nước (Thông tư 11, 12, 13/2021/TT-BXD) hoặc đơn giá thị trường cho công trình dân dụng và công nghiệp.",
  "category": "Bất động sản, Xây dựng & Đấu thầu",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Bộ bản vẽ thiết kế thi công",
      "detail": "Bản vẽ kiến trúc, kết cấu, MEP và chỉ dẫn kỹ thuật (Technical Specification) có ghi rõ chủng loại vật liệu, mác bê tông, chủng loại thép."
    },
    {
      "field": "Mục đích lập dự toán",
      "detail": "Dự toán theo định mức nhà nước (vốn đầu tư công) hay dự toán theo giá thị trường/đơn giá tổng hợp (vốn tư nhân)."
    },
    {
      "field": "Địa điểm và điều kiện thi công",
      "detail": "Tỉnh/thành phố xây dựng (để áp bảng giá nhân công, ca máy, cước vận chuyển), điều kiện mặt bằng chật hẹp hay thi công ban đêm."
    },
    {
      "field": "Báo giá vật tư, thiết bị đầu vào",
      "detail": "Công bố giá vật liệu liên sở địa phương và báo giá nhà cung cấp cho các vật tư đặc thù không có trong thông báo giá."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Phân chia cấu trúc WBS và danh mục công việc (BOQ Structure)",
      "actions": [
        "Chia công trình theo trình tự thi công chuẩn: Phần ngầm (cọc, đào đất, móng, hầm) -> Phần thân (cột, dầm, sàn, xây trát) -> Hoàn thiện (ốp lát, sơn bả, cửa, trần) -> Hệ thống MEP -> Hạ tầng ngoài nhà.",
        "Đặt mã hiệu công tác rõ ràng (theo mã định mức Thông tư 12/2021 hoặc mã WBS nội bộ) kèm đơn vị tính chuẩn (m3, m2, md, tấn, bộ)."
      ]
    },
    {
      "stepTitle": "Đo bóc tiên lượng khối lượng theo quy tắc Thông tư 13/2021/TT-BXD",
      "actions": [
        "Thực hiện bóc tách có diễn giải công thức rõ ràng theo từng trục, tầng (Ví dụ: Dài x Rộng x Cao - Phần giao nhau/lỗ mở) để dễ kiểm tra chéo.",
        "Áp dụng đúng quy tắc trừ phần giao nhau giữa cột, dầm, sàn và trừ lỗ mở cửa trên tường xây theo quy định."
      ]
    },
    {
      "stepTitle": "Xác định đơn giá chi tiết (Vật liệu + Nhân công + Máy thi công)",
      "actions": [
        "Chiết tính đơn giá cho từng mã công việc dựa trên định mức hao phí (VL, NC, MTC) nhân với giá vật tư tại thời điểm lập, đơn giá nhân công và giá ca máy địa phương.",
        "Với dự án tư nhân, kết hợp báo giá thực tế từ các thầu phụ/nhà cung cấp cho các hạng mục đặc thù (nhôm kính, thang máy, điều hòa, PCCC)."
      ]
    },
    {
      "stepTitle": "Tổng hợp chi phí gián tiếp, thu nhập chịu thuế tính trước và VAT",
      "actions": [
        "Tính Chi phí trực tiếp (T = VL + NC + M), sau đó cộng Chi phí gián tiếp (Chi phí chung, lán trại nhà tạm, chi phí một số công việc không xác định được khối lượng từ thiết kế).",
        "Cộng Thu nhập chịu thuế tính trước (tỷ lệ % theo loại công trình tại Thông tư 11/2021/TT-BXD) và Thuế GTGT theo quy định hiện hành."
      ]
    },
    {
      "stepTitle": "Kiểm tra chéo (Sanity Check) và lập bảng tổng hợp dự toán",
      "actions": [
        "So sánh suất chi phí/m2 sàn xây dựng với các công trình tương tự để phát hiện lỗi sai đơn vị tính hoặc bỏ sót hạng mục.",
        "Tách riêng các hạng mục có giá trị lớn (chiếm 80% giá trị như thép, bê tông, MEP, hoàn thiện) để kiểm tra lại khối lượng và báo giá."
      ]
    }
  ],
  "rules": [
    "Giá trị dự toán gói thầu xây dựng (Gxd) = (T + GT + TL) x (1 + VAT), trong đó T = Chi phí trực tiếp, GT = Chi phí gián tiếp, TL = Thu nhập chịu thuế tính trước.",
    "Chi phí nhà tạm để ở và điều hành thi công: thường tính 1,1% (công trình thông thường) hoặc 2,2% (công trình theo tuyến) trên Chi phí trực tiếp (theo Thông tư 11/2021/TT-BXD).",
    "Quy tắc Pareto 80/20 trong kiểm soát BOQ: Tập trung kiểm tra kỹ 20% đầu mục công việc chiếm 80% tổng giá trị gói thầu (bê tông, cốt thép, cốp pha, tường xây, thiết bị MEP chính)."
  ],
  "pitfalls": [
    "Nhầm lẫn đơn vị tính trong bảng BOQ (ví dụ: kg và tấn đối với cốt thép, m2 và m3 đối với tường xây 110/220) làm đội giá hoặc thiếu hụt nghiêm trọng.",
    "Bỏ sót các công việc phụ trợ nhưng tốn chi phí lớn như vận chuyển đổ thải đất đào, biện pháp thi công cừ Larsen/shoring, chống thấm cổ ống.",
    "Áp dụng sai bảng giá vật liệu chưa trừ VAT hoặc chưa tính cước vận chuyển đến chân công trình."
  ],
  "checklist": [
    "Bảng tiên lượng khối lượng (BOQ) chi tiết có bảng diễn giải công thức đo bóc.",
    "Bảng phân tích vật tư, đơn giá chi tiết và tổng hợp dự toán chi phí xây dựng.",
    "Bảng so sánh suất vốn đầu tư/m2 sàn với chuẩn tham chiếu cùng loại công trình.",
    "Danh mục các giả định kỹ thuật và hạng mục tạm tính (Provisional Sums) cần làm rõ."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
