% bga_analysis.m
% BGA Variations Analysis (18 Combinations)
clear; clc; close all;

pop_size = 50;
max_gen = 100;
cr = 0.8;
mr = 0.05;
fitness_func = @(x) -15*sin(2*x).^2 - (x-2).^2 + 160;

disp('Starting BGA 18 Combinations Analysis...');

sel_names = {'Roulette', 'Tournament'};
cx_names = {'OnePoint', 'TwoPoint', 'Uniform'};
mut_names = {'Bit', 'String', 'Uniform'};

results = struct();
counter = 1;

for s = 1:2
    for c = 1:3
        for m = 1:3
            fprintf('Running: Sel=%s, Cx=%s, Mut=%s...\n', sel_names{s}, cx_names{c}, mut_names{m});
            
            [best_x, best_fit, history] = run_bga_var(pop_size, cr, mr, max_gen, fitness_func, s, c, m);
            
            results(counter).sel = sel_names{s};
            results(counter).cx = cx_names{c};
            results(counter).mut = mut_names{m};
            results(counter).best_x = best_x;
            results(counter).best_fit = best_fit;
            
            % Plotting
            fig = figure('Name', sprintf('BGA %s-%s-%s', sel_names{s}, cx_names{c}, mut_names{m}), 'Color', 'w');
            plot(1:max_gen, history, 'b-', 'LineWidth', 1.5);
            title(sprintf('BGA: %s Sel, %s Cx, %s Mut\nBest f(x)=%.4f', sel_names{s}, cx_names{c}, mut_names{m}, best_fit), 'Color', 'k');
            xlabel('Generation', 'Color', 'k'); ylabel('Best Fitness', 'Color', 'k');
            grid on;
            set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k');
            
            drawnow;
            pause(0.5); % 讓使用者短暫觀看圖片
            
            filename = sprintf('BGA_%s_%s_%s.png', sel_names{s}, cx_names{c}, mut_names{m});
            saveas(fig, filename);
            close(fig);
            
            counter = counter + 1;
        end
    end
end

disp('Simulation complete. 18 images saved.');

% Display Results in Command Window
disp(' ');
disp('--- Final Results for 18 Combinations ---');
for i = 1:length(results)
    fprintf('%-10s | %-10s | %-10s -> Best X: %7.4f, Max f(X): %8.4f\n', ...
        results(i).sel, results(i).cx, results(i).mut, results(i).best_x, results(i).best_fit);
end


% =========================================================================
function [best_x, best_fit, history] = run_bga_var(pop_size, cr, mr, max_gen, fitness_func, sel_type, cx_type, mut_type)
    num_bits = 20; % Use 20 bits for better precision
    pop = randi([0 1], pop_size, num_bits);
    history = zeros(max_gen, 1);
    
    for gen = 1:max_gen
        % Decode
        powers = 2.^(num_bits-1:-1:0);
        dec_vals = sum(bsxfun(@times, pop, powers), 2);
        x_vals = -10 + dec_vals * (20 / (2^num_bits - 1));
        
        % Evaluation
        fitness = fitness_func(x_vals);
        % Prevent negative fitness for roulette wheel
        min_fit = min(fitness);
        if min_fit < 0
            fit_adj = fitness - min_fit + 1e-5;
        else
            fit_adj = fitness;
        end
        
        [best_fit, idx] = max(fitness);
        best_x = x_vals(idx);
        history(gen) = best_fit;
        
        % Selection
        new_pop = zeros(size(pop));
        if sel_type == 1 % Roulette Wheel
            prob = fit_adj / sum(fit_adj);
            cum_prob = cumsum(prob);
            for i = 1:pop_size
                r = rand();
                idx = find(cum_prob >= r, 1, 'first');
                new_pop(i,:) = pop(idx,:);
            end
        elseif sel_type == 2 % Tournament
            for i = 1:pop_size
                idx1 = randi([1, pop_size]);
                idx2 = randi([1, pop_size]);
                if fit_adj(idx1) > fit_adj(idx2)
                    new_pop(i,:) = pop(idx1,:);
                else
                    new_pop(i,:) = pop(idx2,:);
                end
            end
        end
        pop = new_pop;
        
        % Crossover
        for i = 1:2:pop_size-1
            if rand() < cr
                temp1 = pop(i,:);
                temp2 = pop(i+1,:);
                if cx_type == 1 % One-point
                    pt = randi([1, num_bits-1]);
                    pop(i,:) = [temp1(1:pt), temp2(pt+1:end)];
                    pop(i+1,:) = [temp2(1:pt), temp1(pt+1:end)];
                elseif cx_type == 2 % Two-point
                    pts = sort(randperm(num_bits-1, 2));
                    pt1 = pts(1); pt2 = pts(2);
                    pop(i,:) = [temp1(1:pt1), temp2(pt1+1:pt2), temp1(pt2+1:end)];
                    pop(i+1,:) = [temp2(1:pt1), temp1(pt1+1:pt2), temp2(pt2+1:end)];
                elseif cx_type == 3 % Uniform
                    mask = rand(1, num_bits) < 0.5;
                    pop(i, mask) = temp2(mask);
                    pop(i+1, mask) = temp1(mask);
                end
            end
        end
        
        % Mutation
        for i = 1:pop_size
            if mut_type == 1 % Bit mutation: flip ONE random bit with probability mr
                if rand() < mr
                    pt = randi([1, num_bits]);
                    pop(i, pt) = 1 - pop(i, pt);
                end
            elseif mut_type == 2 % String mutation: replace entire string with probability mr
                if rand() < mr
                    pop(i,:) = randi([0 1], 1, num_bits);
                end
            elseif mut_type == 3 % Uniform mutation: each bit flips with probability mr
                mut_mask = rand(1, num_bits) < mr;
                pop(i, mut_mask) = 1 - pop(i, mut_mask);
            end
        end
    end
end
