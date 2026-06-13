% run_experiments.m
% Orchestrate simulations for Sim#3 and generate comparison results and figures

clear;
clc;

% Ensure plots directory exists
if ~exist('plots', 'dir')
    mkdir('plots');
end

% Determine if graphical windows can be shown
show_plots = feature('ShowFigureWindows');
if show_plots
    vis_setting = 'on';
else
    vis_setting = 'off';
end

% Common training parameters
epochs = 20000;
seed = 42;

fprintf('=== Starting Sim#3 BPNN Experiments ===\n\n');

%% ==========================================
% Phase 1: Compare Hidden Layer Architectures
% ==========================================
fprintf('--- Running Phase 1: Hidden Layer Architectures ---\n');
hidden_configs = {
    [5], ...
    [10], ...
    [20], ...
    [10, 10]
};
hidden_names = {'[5]', '[10]', '[20]', '[10,10]'};
phase1_eta = 0.5;
phase1_alpha = 0.95;

phase1_results = struct();

% We will also plot a combined comparison plot for Phase 1
fig_comb = figure('Visible', vis_setting, 'Color', 'w');
hold on;
colors = {'r', 'g', 'b', 'k'};

for idx = 1:length(hidden_configs)
    config = hidden_configs{idx};
    name = hidden_names{idx};
    fprintf('Training configuration %s...\n', name);
    
    [net, train_loss, test_loss] = bpnn_simulation(config, phase1_eta, phase1_alpha, epochs, seed);
    
    % Save separate plot for this config
    fig = figure('Visible', vis_setting, 'Color', 'w');
    plot(1:epochs, train_loss, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(1:epochs, test_loss, 'r--', 'LineWidth', 1.5);
    xlabel('Epochs');
    ylabel('E_{av}');
    title(sprintf('Hidden Layer: %s (\\eta=%.1f, \\alpha=%.2f)', name, phase1_eta, phase1_alpha));
    lgd = legend('Train E_{av}', 'Test E_{av}');
    grid on;
    
    % Force black/grey colors for dark-theme environments
    ax = gca;
    ax.Color = 'w';
    ax.XColor = 'k';
    ax.YColor = 'k';
    ax.GridColor = [0.5 0.5 0.5];
    ax.GridAlpha = 0.3;
    ax.Title.Color = 'k';
    ax.XLabel.Color = 'k';
    ax.YLabel.Color = 'k';
    lgd.Color = 'w';
    lgd.TextColor = 'k';
    lgd.EdgeColor = [0.8 0.8 0.8];
    
    saveas(fig, sprintf('plots/phase1_hidden_%s.png', strrep(strrep(name, '[', ''), ']', '')));
    if ~show_plots
        close(fig);
    end
    
    % Add to combined plot
    figure(fig_comb); % Force fig_comb as the active figure
    plot(1:epochs, train_loss, colors{idx}, 'LineWidth', 1.5);
    
    % Record results
    phase1_results(idx).name = name;
    phase1_results(idx).final_train_loss = train_loss(end);
    phase1_results(idx).final_test_loss = test_loss(end);
end

xlabel('Epochs');
ylabel('Train E_{av}');
title('Hidden Layer Architecture Comparison');
lgd = legend(hidden_names);
grid on;

% Force black/grey colors
ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';
ax.GridColor = [0.5 0.5 0.5];
ax.GridAlpha = 0.3;
ax.Title.Color = 'k';
ax.XLabel.Color = 'k';
ax.YLabel.Color = 'k';
lgd.Color = 'w';
lgd.TextColor = 'k';
lgd.EdgeColor = [0.8 0.8 0.8];

saveas(fig_comb, 'plots/phase1_comparison.png');
if ~show_plots
    close(fig_comb);
end

% Determine the best hidden layer based on test loss
[~, best_idx] = min([phase1_results.final_test_loss]);
best_hidden_config = hidden_configs{best_idx};
best_hidden_name = hidden_names{best_idx};
fprintf('\nBest Hidden Layer Architecture is %s with Test E_av = %.6f\n\n', best_hidden_name, phase1_results(best_idx).final_test_loss);


%% ==========================================
% Phase 2: Compare Learning Rate (eta) and Momentum (alpha)
% ==========================================
fprintf('--- Running Phase 2: Learning Rate and Momentum ---\n');
eta_vals = [0.1, 0.5, 1.0];
alpha_vals = [0.9, 0.95, 0.99];

phase2_results = struct();
result_count = 1;

for e_idx = 1:length(eta_vals)
    for a_idx = 1:length(alpha_vals)
        eta = eta_vals(e_idx);
        alpha = alpha_vals(a_idx);
        
        fprintf('Training with eta = %.2f, alpha = %.2f using best structure %s...\n', eta, alpha, best_hidden_name);
        
        [net, train_loss, test_loss] = bpnn_simulation(best_hidden_config, eta, alpha, epochs, seed);
        
        % Save loss curve plot
        fig = figure('Visible', vis_setting, 'Color', 'w');
        plot(1:epochs, train_loss, 'b-', 'LineWidth', 1.5);
        hold on;
        plot(1:epochs, test_loss, 'r--', 'LineWidth', 1.5);
        xlabel('Epochs');
        ylabel('E_{av}');
        title(sprintf('BPNN Training (\\eta=%.2f, \\alpha=%.2f, structure=%s)', eta, alpha, best_hidden_name));
        lgd = legend('Train E_{av}', 'Test E_{av}');
        grid on;
        
        % Force black/grey colors
        ax = gca;
        ax.Color = 'w';
        ax.XColor = 'k';
        ax.YColor = 'k';
        ax.GridColor = [0.5 0.5 0.5];
        ax.GridAlpha = 0.3;
        ax.Title.Color = 'k';
        ax.XLabel.Color = 'k';
        ax.YLabel.Color = 'k';
        lgd.Color = 'w';
        lgd.TextColor = 'k';
        lgd.EdgeColor = [0.8 0.8 0.8];
        
        filename = sprintf('plots/phase2_eta_%.2f_alpha_%.2f.png', eta, alpha);
        saveas(fig, filename);
        if ~show_plots
            close(fig);
        end
        
        % Record results
        phase2_results(result_count).eta = eta;
        phase2_results(result_count).alpha = alpha;
        phase2_results(result_count).final_train_loss = train_loss(end);
        phase2_results(result_count).final_test_loss = test_loss(end);
        
        % If this is the best combination or we just want to save the surface comparison of the best overall
        % We will identify the overall best later, but let's save the network for the best combination.
        phase2_results(result_count).net = net;
        
        result_count = result_count + 1;
    end
end

% Find best eta/alpha overall from Phase 2
[~, best_p2_idx] = min([phase2_results.final_test_loss]);
best_eta = phase2_results(best_p2_idx).eta;
best_alpha = phase2_results(best_p2_idx).alpha;
best_net = phase2_results(best_p2_idx).net;

fprintf('\nBest Config: eta = %.2f, alpha = %.2f with Test E_av = %.6f\n', best_eta, best_alpha, phase2_results(best_p2_idx).final_test_loss);


%% ==========================================
% Generate Function Surface Comparison
% ==========================================
fprintf('Generating surface comparison plots for the best configuration...\n');
[xg, yg] = meshgrid(linspace(-0.8, 0.7, 50), linspace(-0.8, 0.7, 50));
zg_target = 5 * sin(pi * xg.^2) .* sin(2 * pi * yg) + 1;

% Pass through best network
X_grid = [xg(:)'; yg(:)'];
L_best = length(best_net.layer_sizes) - 1;
A_grid = cell(L_best+1, 1);
A_grid{1} = X_grid;
for l = 1:L_best
    A_bar = [A_grid{l}; ones(1, size(A_grid{l}, 2))];
    A_grid{l+1} = 1 ./ (1 + exp(-best_net.W{l} * A_bar));
end
zg_pred_norm = A_grid{L_best+1};
zg_pred = best_net.denormalize_z(zg_pred_norm);
zg_pred = reshape(zg_pred, size(xg));

% Plot side-by-side surface plot
fig_surf = figure('Visible', vis_setting, 'Position', [100, 100, 1100, 450], 'Color', 'w');

subplot(1, 2, 1);
surf(xg, yg, zg_target);
title('Target Function z = 5*sin(\pi x^2)*sin(2\pi y) + 1');
xlabel('x'); ylabel('y'); zlabel('z');
colorbar;
shading interp;
view(135, 30);
grid on;
set(gca, 'Color', 'w');

% Force black/grey colors for target subplot
ax1 = gca;
ax1.Color = 'w';
ax1.XColor = 'k';
ax1.YColor = 'k';
ax1.ZColor = 'k';
ax1.GridColor = [0.5 0.5 0.5];
ax1.GridAlpha = 0.3;
ax1.Title.Color = 'k';
ax1.XLabel.Color = 'k';
ax1.YLabel.Color = 'k';
ax1.ZLabel.Color = 'k';

subplot(1, 2, 2);
surf(xg, yg, zg_pred);
title(sprintf('BPNN Prediction (Structure: %s, \\eta=%.2f, \\alpha=%.2f)', best_hidden_name, best_eta, best_alpha));
xlabel('x'); ylabel('y'); zlabel('z');
colorbar;
shading interp;
view(135, 30);
grid on;
set(gca, 'Color', 'w');

% Force black/grey colors for prediction subplot
ax2 = gca;
ax2.Color = 'w';
ax2.XColor = 'k';
ax2.YColor = 'k';
ax2.ZColor = 'k';
ax2.GridColor = [0.5 0.5 0.5];
ax2.GridAlpha = 0.3;
ax2.Title.Color = 'k';
ax2.XLabel.Color = 'k';
ax2.YLabel.Color = 'k';
ax2.ZLabel.Color = 'k';

saveas(fig_surf, 'plots/surface_comparison.png');
if ~show_plots
    close(fig_surf);
end

%% ==========================================
% Write Results summary file
% ==========================================
fid = fopen('experiment_results.txt', 'w');
fprintf(fid, '=== Sim#3 Experiment Results Summary ===\n');
fprintf(fid, 'Best Hidden Layer Config: %s\n', best_hidden_name);
fprintf(fid, 'Best eta: %.2f, Best alpha: %.2f\n\n', best_eta, best_alpha);

fprintf(fid, '--- Phase 1: Hidden Layer Architectures (eta=%.1f, alpha=%.2f) ---\n', phase1_eta, phase1_alpha);
for idx = 1:length(phase1_results)
    fprintf(fid, 'Config: %s | Train E_av: %.6f | Test E_av: %.6f\n', ...
        phase1_results(idx).name, phase1_results(idx).final_train_loss, phase1_results(idx).final_test_loss);
end

fprintf(fid, '\n--- Phase 2: Learning Rate and Momentum Comparison (Structure: %s) ---\n', best_hidden_name);
for idx = 1:length(phase2_results)
    fprintf(fid, 'eta: %.2f | alpha: %.2f | Train E_av: %.6f | Test E_av: %.6f\n', ...
        phase2_results(idx).eta, phase2_results(idx).alpha, phase2_results(idx).final_train_loss, phase2_results(idx).final_test_loss);
end
fclose(fid);

fprintf('\n=== All Experiments Completed Successfully! ===\n');
