clear; clc; close all;

% ==========================================
% 1. 基本參數與採樣空間
% ==========================================
dx = 0.1; dy = 0.1;
x_range = -4:dx:4;     
y_range = 0:dy:2;       
z_domain = 0:0.1:10;     % 時間 z (分鐘) 0~10
w_domain = 600:5:1200;   % 功率 w (瓦特) 600~1200

% 自定義三角形隸屬函數
my_trimf = @(x, p) max(0, min((x-p(1))/(p(2)-p(1)+eps), (p(3)-x)/(p(3)-p(2)+eps)));
trimf_eval = @(x, p) (x>=p(1) & x<=p(3)) .* my_trimf(x, p) + (p(1)==p(2) & x<=p(1)) + (p(2)==p(3) & x>=p(3));

% 嚴格定義 3 個層級的 MF 參數
x_mf = {[-4, -4, 0], [-2, 0, 2], [0, 4, 4]};          
y_mf = {[0, 0, 1], [0.5, 1, 1.5], [1, 2, 2]};         
z_mf = {[0, 0, 5], [0, 5, 10], [5, 10, 10]};       
w_mf = {[600, 600, 800], [600, 900, 1200], [1000, 1200, 1200]}; 

% 規則矩陣 (1:Low/Light/Short, 2:Med, 3:High/Heavy/Long)
rules = [1 3 3 3; 1 2 2 3; 1 1 1 3; 
         2 3 3 2; 2 2 2 2; 2 1 1 2; 
         3 3 3 1; 3 2 2 1; 3 1 1 1];

% ==========================================
% 2. 核心運算：計算 4 種解模糊化方法
% ==========================================
[X, Y] = meshgrid(x_range, y_range);

% 初始化四種方法的矩陣
Z_cog = zeros(size(X)); W_cog = zeros(size(X));  
Z_ca  = zeros(size(X)); W_ca  = zeros(size(X));  
Z_mom = zeros(size(X)); W_mom = zeros(size(X));  
Z_mmom= zeros(size(X)); W_mmom= zeros(size(X));  

% Modified MOM 需要的中心點參數
time_centers = [0, 5, 10];
pwr_centers = [600, 900, 1200];

disp('正在計算曲面與四種演算法...');

for i = 1:size(X, 1)
    for j = 1:size(X, 2)
        cx = X(i,j); cy = Y(i,j);
        
        z_agg = zeros(size(z_domain)); 
        w_agg = zeros(size(w_domain));
        
        % 用於 Modified MOM 的加權變數
        num_z = 0; den_z = 0;
        num_w = 0; den_w = 0;
        
        % 規則推論 (Mamdani)
        for r = 1:9
            alpha = min(trimf_eval(cx, x_mf{rules(r,1)}), trimf_eval(cy, y_mf{rules(r,2)}));
            if alpha > 0
                % 截斷與合成 (Clipping & Aggregation)
                z_agg = max(z_agg, min(alpha, arrayfun(@(v) trimf_eval(v, z_mf{rules(r,3)}), z_domain)));
                w_agg = max(w_agg, min(alpha, arrayfun(@(v) trimf_eval(v, w_mf{rules(r,4)}), w_domain)));
                
                % Modified MOM 累加計算
                num_z = num_z + alpha * time_centers(rules(r,3));
                den_z = den_z + alpha;
                
                num_w = num_w + alpha * pwr_centers(rules(r,4));
                den_w = den_w + alpha;
            end
        end
        
        % --- 方法 1：COG (重心法) ---
        if sum(z_agg) > 0, Z_cog(i,j) = sum(z_agg .* z_domain) / sum(z_agg); end
        if sum(w_agg) > 0, W_cog(i,j) = sum(w_agg .* w_domain) / sum(w_agg); end
        
        % --- 方法 2：CA (面積等分法 Bisector) ---
        if sum(z_agg) > 0
            cum_z = cumsum(z_agg);
            [~, idx_ca_z] = min(abs(cum_z - cum_z(end)/2));
            Z_ca(i,j) = z_domain(idx_ca_z);
        end
        if sum(w_agg) > 0
            cum_w = cumsum(w_agg);
            [~, idx_ca_w] = min(abs(cum_w - cum_w(end)/2));
            W_ca(i,j) = w_domain(idx_ca_w);
        end
        
        % --- 方法 3：MOM (最大平均法) ---
        if sum(z_agg) > 0
            max_z = max(z_agg);
            Z_mom(i,j) = mean(z_domain(z_agg == max_z));
        end
        if sum(w_agg) > 0
            max_w = max(w_agg);
            W_mom(i,j) = mean(w_domain(w_agg == max_w));
        end
        
        % --- 方法 4：Modified MOM (修正型最大平均法) ---
        if den_z > 0, Z_mmom(i,j) = num_z / den_z; end
        if den_w > 0, W_mmom(i,j) = num_w / den_w; end
        
    end
end

% ==========================================
% 3. 繪圖階段：將 4 種方法的結果畫在同一張圖表比較
% ==========================================

% --- 1. 時間 (Time) 曲面比較圖 ---
figure('Name', 'Time Surface Comparison', 'Position', [100, 100, 1000, 800]);

subplot(2, 2, 1);
surf(X, Y, Z_cog, 'EdgeColor', 'none'); colormap('parula');
title('1. COG (重心法) - 時間'); xlabel('溫度'); ylabel('重量'); zlabel('時間');

subplot(2, 2, 2);
surf(X, Y, Z_ca, 'EdgeColor', 'none'); colormap('parula');
title('2. CA (面積等分法) - 時間'); xlabel('溫度'); ylabel('重量'); zlabel('時間');

subplot(2, 2, 3);
surf(X, Y, Z_mom, 'EdgeColor', 'none'); colormap('parula');
title('3. MOM (最大平均法) - 時間'); xlabel('溫度'); ylabel('重量'); zlabel('時間');

subplot(2, 2, 4);
surf(X, Y, Z_mmom, 'EdgeColor', 'none'); colormap('parula');
title('4. Modified MOM - 時間'); xlabel('溫度'); ylabel('重量'); zlabel('時間');

% --- 2. 功率 (Power) 曲面比較圖 ---
figure('Name', 'Power Surface Comparison', 'Position', [150, 150, 1000, 800]);

subplot(2, 2, 1);
surf(X, Y, W_cog, 'EdgeColor', 'none'); colormap('hot');
title('1. COG (重心法) - 功率'); xlabel('溫度'); ylabel('重量'); zlabel('功率');

subplot(2, 2, 2);
surf(X, Y, W_ca, 'EdgeColor', 'none'); colormap('hot');
title('2. CA (面積等分法) - 功率'); xlabel('溫度'); ylabel('重量'); zlabel('功率');

subplot(2, 2, 3);
surf(X, Y, W_mom, 'EdgeColor', 'none'); colormap('hot');
title('3. MOM (最大平均法) - 功率'); xlabel('溫度'); ylabel('重量'); zlabel('功率');

subplot(2, 2, 4);
surf(X, Y, W_mmom, 'EdgeColor', 'none'); colormap('hot');
title('4. Modified MOM - 功率'); xlabel('溫度'); ylabel('重量'); zlabel('功率');

% ==========================================
% 4. 匯出 1,701 筆完整 CSV 數據表 (使用 COG 基準)
% ==========================================
disp('正在將 COG 基準數據匯出 CSV...');
total_rows = length(x_range) * length(y_range);
full_table_data = zeros(total_rows, 4);
row_idx = 1;

for i = 1:size(X, 1)
    for j = 1:size(X, 2)
        full_table_data(row_idx, :) = [X(i,j), Y(i,j), Z_cog(i,j), W_cog(i,j)];
        row_idx = row_idx + 1;
    end
end

T = array2table(full_table_data, 'VariableNames', {'Temp_x', 'Weight_y', 'Time_z_min', 'Power_w_Watt'});
writetable(T, 'Full_Simulation_Table_Compared.csv');
disp('計算完成！完整數據已儲存為 "Full_Simulation_Table_Compared.csv"');