%% Define network domains
SC = [1, 2, 3, 4, 5];
AU = [6, 7];
SM = [8, 9, 10, 11, 12, 13, 14, 15, 16];
VI = [17, 18, 19, 20, 21, 22, 23, 24, 25];
CC = [26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42];
DMN = [43, 44, 45, 46, 47, 48, 49];
CB = [50, 51, 52, 53];
Free = 54:85;

%% Without free components
idx_comp_select = [SC,AU,SM,VI,CC,DMN,CB];
comp_network_names = {'SC',SC; 'AU',AU; 'SM',SM; 'VI',VI; 'CC',CC; 'DMN',DMN; 'CB',CB};
save('resources/network_config.mat', 'idx_comp_select', 'comp_network_names');

%% With free components
idx_comp_select = [SC,AU,SM,VI,CC,DMN,CB,Free];
comp_network_names = {'SC',SC; 'AU',AU; 'SM',SM; 'VI',VI; 'CC',CC; 'DMN',DMN; 'CB',CB; 'Free',Free};
save('resources/network_config_free.mat', 'idx_comp_select', 'comp_network_names');