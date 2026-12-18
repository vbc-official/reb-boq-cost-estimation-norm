import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
