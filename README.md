# Intelligent System 2026

智慧系統課程的作業、報告與程式碼總倉庫。

---

## 目錄

- [課程說明](#課程說明)
- [專案結構](#專案結構)
- [HomeWork 1 — 智慧微波爐模糊控制系統](#homework-1--智慧微波爐模糊控制系統)
  - [系統概述](#系統概述)
  - [輸入與輸出變數](#輸入與輸出變數)
  - [模糊規則庫](#模糊規則庫)
  - [解模糊化方法](#解模糊化方法)
  - [執行方式](#執行方式)
  - [輸出成果](#輸出成果)
- [環境需求](#環境需求)

---

## 課程說明

本倉庫收錄「智慧系統」課程（2026 年）的所有作業與期中/期末成果，內容涵蓋模糊邏輯、模糊推論系統設計與模擬分析。

---

## 專案結構

```
Intelligent_System_2026/
└── HomeWork1/
    ├── Mandani_Fuzzy_Inference_makeTable.m   # MATLAB 主程式（Mamdani 模糊推論）
    ├── Full_Simulation_Table.csv             # 1,701 筆完整模擬輸出資料
    ├── Fuzzy_code.png                        # 程式截圖
    ├── Fuzzy_code1.png
    ├── Fuzzy_code2.png
    ├── Fuzzy_code3.png
    ├── fuzzy0_gp1.png                        # 模糊曲面圖（時間輸出）
    ├── fuzzy0_gp2.png                        # 模糊曲面圖（功率輸出）
    ├── fuzzy_gp1.png
    ├── fuzzy_gp2.png
    ├── fuzzy_wgp1.png
    ├── fuzzy_wgp2.png
    ├── midterm_report.pdf                    # 期中報告（PDF）
    ├── 智慧微波爐模糊控制系統設計與模擬.pdf  # 完整報告（中文 PDF）
    └── 智慧微波爐模糊控制系統設計與模擬.pptx # 簡報（中文 PPTX）
```

---

## HomeWork 1 — 智慧微波爐模糊控制系統

### 系統概述

本作業設計一套基於 **Mamdani 模糊推論**的智慧微波爐控制系統，依據食物的**溫度**與**重量**，自動決定最佳的**加熱時間**與**微波功率**。系統共定義 9 條模糊規則，並比較 4 種解模糊化方法的輸出差異。

### 輸入與輸出變數

| 變數 | 描述 | 範圍 | 語言值 |
|------|------|------|--------|
| **x（溫度）** | 食物初始溫度 | −4 ∼ 4（正規化） | Low / Medium / High |
| **y（重量）** | 食物重量 | 0 ∼ 2 kg | Light / Medium / Heavy |
| **z（時間）** | 加熱時間（輸出） | 0 ∼ 10 分鐘 | Short / Medium / Long |
| **w（功率）** | 微波功率（輸出） | 600 ∼ 1200 W | Low / Medium / High |

所有輸入與輸出的隸屬函數均採用**三角形（Triangular）**隸屬函數。

### 模糊規則庫

規則矩陣共 9 條，格式為 `[溫度等級, 重量等級, 時間等級, 功率等級]`：

| 溫度 \ 重量 | Light | Medium | Heavy |
|------------|-------|--------|-------|
| **Low**    | Short / High | Medium / High | Long / High |
| **Medium** | Short / Medium | Medium / Medium | Long / Medium |
| **High**   | Short / Low | Medium / Low | Long / Low |

### 解模糊化方法

程式實作並比較以下四種方法：

| 方法 | 說明 |
|------|------|
| **COG** | 重心法（Center of Gravity） |
| **CA** | 面積等分法（Bisector / Center of Area） |
| **MOM** | 最大平均法（Mean of Maximum） |
| **Modified MOM** | 修正型最大平均法（以規則激發強度加權平均各輸出中心） |

### 執行方式

1. 確認已安裝 **MATLAB**（建議 R2021a 以上版本）。
2. 開啟 MATLAB，將工作目錄切換至 `HomeWork1/`。
3. 執行主程式：

```matlab
run('Mandani_Fuzzy_Inference_makeTable.m')
```

4. 程式將自動：
   - 計算所有 (x, y) 組合下四種方法的輸出
   - 繪製**時間**與**功率**的 2×2 曲面比較圖（共兩張）
   - 將 COG 基準數據匯出為 `Full_Simulation_Table_Compared.csv`

### 輸出成果

- **曲面圖**：比較 COG、CA、MOM、Modified MOM 在時間與功率輸出的差異
- **CSV 數據表**：包含 `Temp_x`、`Weight_y`、`Time_z_min`、`Power_w_Watt` 四欄的完整模擬數據（1,701 筆）

---

## 環境需求

- **MATLAB** R2021a 或以上版本（使用內建函式 `meshgrid`、`surf`、`array2table`、`writetable`）
- 不需要額外安裝 Fuzzy Logic Toolbox（本程式自行實作所有隸屬函數與推論邏輯）
