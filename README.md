# Lập Bảng tiên lượng khối lượng (BOQ) và dự toán chi phí xây dựng

> **Nhóm chuyên môn:** Bất động sản, Xây dựng & Đấu thầu | **Kho độc lập:** `vbc-official/reb-boq-cost-estimation-norm` | **Giấy phép:** MIT

Hướng dẫn bóc tách khối lượng (BOQ) từ bản vẽ thiết kế và lập dự toán chi phí xây dựng chi tiết theo định mức nhà nước (Thông tư 11, 12, 13/2021/TT-BXD) hoặc đơn giá thị trường cho công trình dân dụng và công nghiệp.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Lập Bảng tiên lượng khối lượng (BOQ) và dự toán chi phí xây dựng** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Khi chủ đầu tư lập dự toán gói thầu để mời thầu hoặc kiểm soát ngân sách thi công.
- Khi nhà thầu bóc tách khối lượng từ bản vẽ mời thầu để kiểm tra BOQ và lập giá dự thầu cạnh tranh.
- Khi cần đối chiếu khối lượng phát sinh hoặc thanh quyết toán hợp đồng theo đơn giá cố định/điều chỉnh.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `reb-boq-cost-estimation-norm` để thực hiện: Lập Bảng tiên lượng khối lượng (BOQ) và dự toán chi phí xây dựng."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Lập Bảng tiên lượng khối lượng (BOQ) và dự toán chi phí xây dựng."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Lập Bảng tiên lượng khối lượng (BOQ) và dự toán chi phí xây dựng."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Nghị định 10/2021/NĐ-CP về quản lý chi phí đầu tư xây dựng.
- Thông tư 11/2021/TT-BXD (xác định và quản lý chi phí), Thông tư 12/2021/TT-BXD (định mức xây dựng) và Thông tư 13/2021/TT-BXD (phương pháp xác định các chỉ tiêu kinh tế kỹ thuật và đo bóc khối lượng).
- Công bố đơn giá nhân công, giá ca máy và chỉ số giá xây dựng hàng quý của Sở Xây dựng địa phương.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Bộ bản vẽ thiết kế thi công** | Bản vẽ kiến trúc, kết cấu, MEP và chỉ dẫn kỹ thuật (Technical Specification) có ghi rõ chủng loại vật liệu, mác bê tông, chủng loại thép. |
| **Mục đích lập dự toán** | Dự toán theo định mức nhà nước (vốn đầu tư công) hay dự toán theo giá thị trường/đơn giá tổng hợp (vốn tư nhân). |
| **Địa điểm và điều kiện thi công** | Tỉnh/thành phố xây dựng (để áp bảng giá nhân công, ca máy, cước vận chuyển), điều kiện mặt bằng chật hẹp hay thi công ban đêm. |
| **Báo giá vật tư, thiết bị đầu vào** | Công bố giá vật liệu liên sở địa phương và báo giá nhà cung cấp cho các vật tư đặc thù không có trong thông báo giá. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Bộ bản vẽ thiết kế thi công": "<Bản vẽ kiến trúc, kết cấu, MEP và chỉ dẫn kỹ thu>",
  "Mục đích lập dự toán": "<Dự toán theo định mức nhà nước (vốn đầu tư công)>",
  "Địa điểm và điều kiện thi công": "<Tỉnh/thành phố xây dựng (để áp bảng giá nhân côn>",
  "Báo giá vật tư, thiết bị đầu vào": "<Công bố giá vật liệu liên sở địa phương và báo g>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Phân chia cấu trúc WBS và danh mục công việc (BOQ Structure)
  - Chia công trình theo trình tự thi công chuẩn: Phần ngầm (cọc, đào đất, móng, hầm) -> Phần thân (cột, dầm, sàn, xây trát) -> Hoàn thiện (ốp lát, sơn bả, cửa, trần) -> Hệ thống MEP -> Hạ tầng ngoài nhà.
  - Đặt mã hiệu công tác rõ ràng (theo mã định mức Thông tư 12/2021 hoặc mã WBS nội bộ) kèm đơn vị tính chuẩn (m3, m2, md, tấn, bộ).

### Bước 2: Đo bóc tiên lượng khối lượng theo quy tắc Thông tư 13/2021/TT-BXD
  - Thực hiện bóc tách có diễn giải công thức rõ ràng theo từng trục, tầng (Ví dụ: Dài x Rộng x Cao - Phần giao nhau/lỗ mở) để dễ kiểm tra chéo.
  - Áp dụng đúng quy tắc trừ phần giao nhau giữa cột, dầm, sàn và trừ lỗ mở cửa trên tường xây theo quy định.

### Bước 3: Xác định đơn giá chi tiết (Vật liệu + Nhân công + Máy thi công)
  - Chiết tính đơn giá cho từng mã công việc dựa trên định mức hao phí (VL, NC, MTC) nhân với giá vật tư tại thời điểm lập, đơn giá nhân công và giá ca máy địa phương.
  - Với dự án tư nhân, kết hợp báo giá thực tế từ các thầu phụ/nhà cung cấp cho các hạng mục đặc thù (nhôm kính, thang máy, điều hòa, PCCC).

### Bước 4: Tổng hợp chi phí gián tiếp, thu nhập chịu thuế tính trước và VAT
  - Tính Chi phí trực tiếp (T = VL + NC + M), sau đó cộng Chi phí gián tiếp (Chi phí chung, lán trại nhà tạm, chi phí một số công việc không xác định được khối lượng từ thiết kế).
  - Cộng Thu nhập chịu thuế tính trước (tỷ lệ % theo loại công trình tại Thông tư 11/2021/TT-BXD) và Thuế GTGT theo quy định hiện hành.

### Bước 5: Kiểm tra chéo (Sanity Check) và lập bảng tổng hợp dự toán
  - So sánh suất chi phí/m2 sàn xây dựng với các công trình tương tự để phát hiện lỗi sai đơn vị tính hoặc bỏ sót hạng mục.
  - Tách riêng các hạng mục có giá trị lớn (chiếm 80% giá trị như thép, bê tông, MEP, hoàn thiện) để kiểm tra lại khối lượng và báo giá.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Giá trị dự toán gói thầu xây dựng (Gxd) = (T + GT + TL) x (1 + VAT), trong đó T = Chi phí trực tiếp, GT = Chi phí gián tiếp, TL = Thu nhập chịu thuế tính trước.
- Chi phí nhà tạm để ở và điều hành thi công: thường tính 1,1% (công trình thông thường) hoặc 2,2% (công trình theo tuyến) trên Chi phí trực tiếp (theo Thông tư 11/2021/TT-BXD).
- Quy tắc Pareto 80/20 trong kiểm soát BOQ: Tập trung kiểm tra kỹ 20% đầu mục công việc chiếm 80% tổng giá trị gói thầu (bê tông, cốt thép, cốp pha, tường xây, thiết bị MEP chính).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Nhầm lẫn đơn vị tính trong bảng BOQ (ví dụ: kg và tấn đối với cốt thép, m2 và m3 đối với tường xây 110/220) làm đội giá hoặc thiếu hụt nghiêm trọng.
- [!] Bỏ sót các công việc phụ trợ nhưng tốn chi phí lớn như vận chuyển đổ thải đất đào, biện pháp thi công cừ Larsen/shoring, chống thấm cổ ống.
- [!] Áp dụng sai bảng giá vật liệu chưa trừ VAT hoặc chưa tính cước vận chuyển đến chân công trình.

### Checklist đầu ra bắt buộc
- [ ] Bảng tiên lượng khối lượng (BOQ) chi tiết có bảng diễn giải công thức đo bóc.
- [ ] Bảng phân tích vật tư, đơn giá chi tiết và tổng hợp dự toán chi phí xây dựng.
- [ ] Bảng so sánh suất vốn đầu tư/m2 sàn với chuẩn tham chiếu cùng loại công trình.
- [ ] Danh mục các giả định kỹ thuật và hạng mục tạm tính (Provisional Sums) cần làm rõ.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/reb-boq-cost-estimation-norm.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\reb-boq-cost-estimation-norm` (Windows) hoặc `~/.gemini/config/plugins/reb-boq-cost-estimation-norm` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/reb-boq-cost-estimation-norm/` vào `.agents/skills/reb-boq-cost-estimation-norm` hoặc `.claude/skills/reb-boq-cost-estimation-norm`.

### Cấu trúc tệp trong Repository
```text
reb-boq-cost-estimation-norm/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/reb-boq-cost-estimation-norm/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
