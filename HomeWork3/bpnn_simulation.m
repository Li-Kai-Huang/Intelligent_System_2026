function [net, train_loss_history, test_loss_history] = bpnn_simulation(hidden_dims, eta, alpha, epochs, seed)
    % bpnn_simulation Train a BPNN on the function approximation task
    %
    % Inputs:
    %   hidden_dims - Vector of hidden layer sizes (e.g., [10] or [10 10])
    %   eta         - Learning rate
    %   alpha       - Momentum constant
    %   epochs      - Number of epochs to train
    %   seed        - Random seed for reproducibility
    %
    % Outputs:
    %   net         - Struct containing weights, biases, and normalization parameters
    %   train_loss_history - Array of train Eav per epoch
    %   test_loss_history  - Array of test Eav per epoch

    if nargin < 5
        seed = 42;
    end
    rng(seed);

    % 1. Generate patterns
    % -0.8 <= x, y <= 0.7
    N_train = 300;
    N_test = 100;
    
    [X_train, Y_train] = generate_data(N_train);
    [X_test, Y_test] = generate_data(N_test);

    % 2. Normalization
    % Output z needs to be normalized to [0.2, 0.8] based on range [-5, 10]
    z_min = -5;
    z_max = 10;
    a = 0.2;
    b = 0.8;

    normalize_z = @(z) ((z - z_min) / (z_max - z_min)) * (b - a) + a;
    denormalize_z = @(z_norm) ((z_norm - a) / (b - a)) * (z_max - z_min) + z_min;

    Y_train_norm = normalize_z(Y_train);
    Y_test_norm = normalize_z(Y_test);

    % 3. Initialize Network weights
    % Layers: Input (2) -> Hidden Layers (hidden_dims) -> Output (1)
    layer_sizes = [2, hidden_dims, 1];
    L = length(layer_sizes) - 1; % Number of weight layers
    
    W = cell(L, 1);
    W_prev = cell(L, 1); % For momentum
    
    % Weights initialization in range [-0.5, 0.5]
    % W{l} is size layer_sizes(l+1) x (layer_sizes(l) + 1) to include bias
    for l = 1:L
        W{l} = -0.5 + 1.0 * rand(layer_sizes(l+1), layer_sizes(l) + 1);
        W_prev{l} = zeros(size(W{l}));
    end

    % 4. Training Loop (Batch Mode)
    train_loss_history = zeros(epochs, 1);
    test_loss_history = zeros(epochs, 1);

    % Sigmoid activation function
    sigmoid = @(v) 1 ./ (1 + exp(-v));
    
    for epoch = 1:epochs
        % --- Forward Pass ---
        % We process all patterns simultaneously (vectorized batch mode)
        % For each layer l, A{l} is the activations. A{1} is input X_train.
        A = cell(L+1, 1);
        A{1} = X_train;
        
        for l = 1:L
            % Add bias term (row of ones) to input of layer l
            A_bar = [A{l}; ones(1, size(A{l}, 2))];
            V = W{l} * A_bar;
            A{l+1} = sigmoid(V);
        end
        Y_pred_norm = A{L+1};

        % Compute Training Error Eav (normalized scale)
        E_train = Y_train_norm - Y_pred_norm;
        Eav_train = 0.5 * mean(sum(E_train.^2, 1));
        train_loss_history(epoch) = Eav_train;

        % --- Backward Pass ---
        delta = cell(L, 1);
        % Output layer local gradient
        delta{L} = E_train .* Y_pred_norm .* (1 - Y_pred_norm);
        
        % Hidden layers local gradients
        for l = L-1:-1:1
            % Exclude bias weight column from backpropagated delta
            W_nobias = W{l+1}(:, 1:end-1);
            delta{l} = A{l+1} .* (1 - A{l+1}) .* (W_nobias' * delta{l+1});
        end

        % --- Weight Update (Batch Mode with Momentum) ---
        for l = 1:L
            A_bar = [A{l}; ones(1, size(A{l}, 2))];
            % Average gradient over the batch
            grad = delta{l} * A_bar' / size(X_train, 2);
            
            % Weight update rule: W_new = W_old + eta * grad + alpha * delta_W_prev
            delta_W = eta * grad + alpha * W_prev{l};
            W{l} = W{l} + delta_W;
            W_prev{l} = delta_W;
        end

        % --- Test Set Evaluation ---
        % Forward pass for test set
        A_test = cell(L+1, 1);
        A_test{1} = X_test;
        for l = 1:L
            A_test_bar = [A_test{l}; ones(1, size(A_test{l}, 2))];
            V_test = W{l} * A_test_bar;
            A_test{l+1} = sigmoid(V_test);
        end
        Y_test_pred_norm = A_test{L+1};
        E_test = Y_test_norm - Y_test_pred_norm;
        Eav_test = 0.5 * mean(sum(E_test.^2, 1));
        test_loss_history(epoch) = Eav_test;
    end

    % Store net details
    net.W = W;
    net.layer_sizes = layer_sizes;
    net.X_train = X_train;
    net.Y_train = Y_train;
    net.X_test = X_test;
    net.Y_test = Y_test;
    net.z_min = z_min;
    net.z_max = z_max;
    net.a = a;
    net.b = b;
    net.normalize_z = normalize_z;
    net.denormalize_z = denormalize_z;
end

function [X, Y] = generate_data(N)
    % Generate inputs x, y in range [-0.8, 0.7]
    x_min = -0.8;
    x_max = 0.7;
    y_min = -0.8;
    y_max = 0.7;
    
    x = x_min + (x_max - x_min) * rand(1, N);
    y = y_min + (y_max - y_min) * rand(1, N);
    
    % Compute target output z = 5 * sin(pi * x^2) * sin(2 * pi * y) + 1
    z = 5 * sin(pi * x.^2) .* sin(2 * pi * y) + 1;
    
    X = [x; y];
    Y = z;
end
