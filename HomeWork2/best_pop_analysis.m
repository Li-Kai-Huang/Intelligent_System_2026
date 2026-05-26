% best_pop_analysis.m
% 根據先前的測試結果，在此設定三種演算法的最強組合，並測試族群大小的影響。
clear; clc; close all;

% BGA 最佳設定 (參考 bga_analysis.m)
% 選擇(sel): 1=Roulette, 2=Tournament
% 交配(cx) : 1=OnePoint, 2=TwoPoint, 3=Uniform
% 突變(mut): 1=Bit, 2=String, 3=Uniform
best_bga_sel = 2; % Tournament
best_bga_cx  = 1; % OnePoint
best_bga_mut = 1; % Bit

% RGA 最佳設定 (參考 rga_analysis.m)
% 選擇(sel): 1=Roulette, 2=Tournament
% 交配(cx) : 1=PullAway, 2=GetCloser
% 突變步長 S 值
best_rga_sel = 2; % Tournament
best_rga_cx  = 2; % GetCloser
best_rga_S   = 1.0; 

% EA 最佳設定 (參考 ea_analysis.m)
% 選擇(sel): 1=Roulette, 2=Tournament
% 交配(cx) : 1=Average, 2=ConvexComb
% 突變半徑 r 值
best_ea_sel = 2; % Tournament
best_ea_cx  = 2; % ConvexComb
best_ea_r   = 1.0;

% =========================================================================

pop_sizes = [10, 30, 100];
cr = 0.8;
mr = 0.1;
max_gen = 100;
fitness_func = @(x) -15*sin(2*x).^2 - (x-2).^2 + 160;

results = struct();

disp('Starting Phase 2: Best Configurations vs Population Size...');

for i = 1:length(pop_sizes)
    pop = pop_sizes(i);
    fprintf('Running Population Size = %d\n', pop);
    
    % BGA
    [bga_x, bga_fit, bga_hist] = run_bga_var(pop, cr, mr, max_gen, fitness_func, best_bga_sel, best_bga_cx, best_bga_mut);
    
    % RGA
    [rga_x, rga_fit, rga_hist] = run_rga_var(pop, cr, mr, max_gen, fitness_func, best_rga_sel, best_rga_cx, best_rga_S);
    
    % EA
    [ea_x, ea_fit, ea_hist] = run_ea_var(pop, cr, mr, max_gen, fitness_func, best_ea_sel, best_ea_cx, best_ea_r);
    
    % Store
    results(i).pop = pop;
    results(i).bga_x = bga_x; results(i).bga_fit = bga_fit;
    results(i).rga_x = rga_x; results(i).rga_fit = rga_fit;
    results(i).ea_x = ea_x;   results(i).ea_fit = ea_fit;
    
    % Plot
    fig = figure('Name', sprintf('Best Config - Pop Size %d', pop), 'Position', [100, 100, 800, 600], 'Color', 'w');
    plot(1:max_gen, bga_hist, 'b-', 'LineWidth', 1.5); hold on;
    plot(1:max_gen, rga_hist, 'r--', 'LineWidth', 1.5);
    plot(1:max_gen, ea_hist, 'k:', 'LineWidth', 1.5);
    title(sprintf('Convergence with Best Configurations (Pop=%d)', pop), 'Color', 'k');
    xlabel('Generation', 'Color', 'k'); ylabel('Best Fitness', 'Color', 'k');
    lgd = legend('BGA (Best)', 'RGA (Best)', 'EA (Best)', 'Location', 'best');
    set(lgd, 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');
    grid on;
    set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k');
    
    drawnow;
    pause(0.5); % 讓使用者短暫觀看圖片
    
    filename = sprintf('Best_Convergence_Pop_%d.png', pop);
    saveas(fig, filename);
    close(fig);
end

disp('Simulation complete. 3 comparison images saved.');

% Display Results in Command Window
disp(' ');
disp('--- Final Results (Best Configurations) ---');
for i = 1:length(results)
    fprintf('Pop Size: %d\n', results(i).pop);
    fprintf('  BGA: Best x = %7.4f, Max f(x) = %8.4f\n', results(i).bga_x, results(i).bga_fit);
    fprintf('  RGA: Best x = %7.4f, Max f(x) = %8.4f\n', results(i).rga_x, results(i).rga_fit);
    fprintf('  EA:  Best x = %7.4f, Max f(x) = %8.4f\n', results(i).ea_x, results(i).ea_fit);
end

% =========================================================================
% BGA 核心
function [best_x, best_fit, history] = run_bga_var(pop_size, cr, mr, max_gen, fitness_func, sel_type, cx_type, mut_type)
    num_bits = 20;
    pop = randi([0 1], pop_size, num_bits);
    history = zeros(max_gen, 1);
    for gen = 1:max_gen
        powers = 2.^(num_bits-1:-1:0);
        dec_vals = sum(bsxfun(@times, pop, powers), 2);
        x_vals = -10 + dec_vals * (20 / (2^num_bits - 1));
        fitness = fitness_func(x_vals);
        min_fit = min(fitness);
        if min_fit < 0; fit_adj = fitness - min_fit + 1e-5; else; fit_adj = fitness; end
        [best_fit, idx] = max(fitness);
        best_x = x_vals(idx); history(gen) = best_fit;
        new_pop = zeros(size(pop));
        if sel_type == 1 % Roulette
            prob = fit_adj / sum(fit_adj); cum_prob = cumsum(prob);
            for i = 1:pop_size
                r = rand(); idx_sel = find(cum_prob >= r, 1, 'first');
                new_pop(i,:) = pop(idx_sel,:);
            end
        else % Tournament
            for i = 1:pop_size
                idx1 = randi([1, pop_size]); idx2 = randi([1, pop_size]);
                if fit_adj(idx1) > fit_adj(idx2); new_pop(i,:) = pop(idx1,:); else; new_pop(i,:) = pop(idx2,:); end
            end
        end
        pop = new_pop;
        for i = 1:2:pop_size-1
            if rand() < cr
                t1 = pop(i,:); t2 = pop(i+1,:);
                if cx_type == 1; pt = randi([1, num_bits-1]); pop(i,:) = [t1(1:pt), t2(pt+1:end)]; pop(i+1,:) = [t2(1:pt), t1(pt+1:end)];
                elseif cx_type == 2; pts = sort(randperm(num_bits-1, 2)); p1 = pts(1); p2 = pts(2); pop(i,:) = [t1(1:p1), t2(p1+1:p2), t1(p2+1:end)]; pop(i+1,:) = [t2(1:p1), t1(p1+1:p2), t2(p2+1:end)];
                else; mask = rand(1, num_bits) < 0.5; pop(i, mask) = t2(mask); pop(i+1, mask) = t1(mask); end
            end
        end
        for i = 1:pop_size
            if mut_type == 1; if rand() < mr; pt = randi([1, num_bits]); pop(i, pt) = 1 - pop(i, pt); end
            elseif mut_type == 2; if rand() < mr; pop(i,:) = randi([0 1], 1, num_bits); end
            else; mut_mask = rand(1, num_bits) < mr; pop(i, mut_mask) = 1 - pop(i, mut_mask); end
        end
    end
end

% RGA 核心
function [best_x, best_fit, history] = run_rga_var(pop_size, cr, mr, max_gen, fitness_func, sel_type, cx_type, S_val)
    pop = -10 + 20 * rand(pop_size, 1);
    history = zeros(max_gen, 1);
    for gen = 1:max_gen
        fitness = fitness_func(pop);
        min_fit = min(fitness);
        if min_fit < 0; fit_adj = fitness - min_fit + 1e-5; else; fit_adj = fitness; end
        [best_fit, idx] = max(fitness);
        best_x = pop(idx); history(gen) = best_fit;
        new_pop = zeros(size(pop));
        if sel_type == 1 % Roulette
            prob = fit_adj / sum(fit_adj); cum_prob = cumsum(prob);
            for i = 1:pop_size
                r = rand(); idx_sel = find(cum_prob >= r, 1, 'first'); new_pop(i) = pop(idx_sel);
            end
        else % Tournament
            for i = 1:pop_size
                idx1 = randi([1, pop_size]); idx2 = randi([1, pop_size]);
                if fit_adj(idx1) > fit_adj(idx2); new_pop(i) = pop(idx1); else; new_pop(i) = pop(idx2); end
            end
        end
        pop = new_pop;
        for i = 1:2:pop_size-1
            if rand() < cr
                p1 = pop(i); p2 = pop(i+1); r_val = rand();
                if cx_type == 1 % Pull Away
                    dist = abs(p1 - p2);
                    if p1 < p2; pop(i) = p1 - r_val * dist; pop(i+1) = p2 + r_val * dist;
                    else; pop(i) = p1 + r_val * dist; pop(i+1) = p2 - r_val * dist; end
                else % Get Closer
                    pop(i) = r_val * p1 + (1 - r_val) * p2; pop(i+1) = (1 - r_val) * p1 + r_val * p2;
                end
            end
        end
        pop = max(min(pop, 10), -10);
        for i = 1:pop_size
            if rand() < mr; pop(i) = pop(i) + S_val * randn(); end
        end
        pop = max(min(pop, 10), -10);
    end
end

% EA 核心
function [best_x, best_fit, history] = run_ea_var(pop_size, cr, mr, max_gen, fitness_func, sel_type, cx_type, r_val)
    pop = -10 + 20 * rand(pop_size, 1);
    history = zeros(max_gen, 1);
    for gen = 1:max_gen
        fitness = fitness_func(pop);
        min_fit = min(fitness);
        if min_fit < 0; fit_adj = fitness - min_fit + 1e-5; else; fit_adj = fitness; end
        [best_fit, idx] = max(fitness);
        best_x = pop(idx); history(gen) = best_fit;
        new_pop = zeros(size(pop));
        if sel_type == 1 % Roulette
            prob = fit_adj / sum(fit_adj); cum_prob = cumsum(prob);
            for i = 1:pop_size
                r_num = rand(); idx_sel = find(cum_prob >= r_num, 1, 'first'); new_pop(i) = pop(idx_sel);
            end
        else % Tournament
            for i = 1:pop_size
                idx1 = randi([1, pop_size]); idx2 = randi([1, pop_size]);
                if fit_adj(idx1) > fit_adj(idx2); new_pop(i) = pop(idx1); else; new_pop(i) = pop(idx2); end
            end
        end
        pop = new_pop;
        for i = 1:2:pop_size-1
            if rand() < cr
                p1 = pop(i); p2 = pop(i+1);
                if cx_type == 1 % Average
                    avg_val = 0.5 * (p1 + p2); pop(i) = avg_val; pop(i+1) = avg_val;
                else % Convex
                    alpha = rand(); pop(i) = alpha * p1 + (1 - alpha) * p2; pop(i+1) = (1 - alpha) * p1 + alpha * p2;
                end
            end
        end
        pop = max(min(pop, 10), -10);
        for i = 1:pop_size
            if rand() < mr; pop(i) = pop(i) + r_val * randn(); end
        end
        pop = max(min(pop, 10), -10);
    end
end
