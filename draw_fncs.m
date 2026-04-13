function draw_fncs(algo_names,algo_titles,conditions,condition_titles,options)
arguments
    algo_names = {'RGCA','regIVA_G','ar_cIVAG','tf_cIVAG'}
    algo_titles = {'RGCA','regIVA-G','ar-cIVAG','tf-cIVAG'}
    conditions = {'All_subjects','HC','SZ','HC_minus_SZ','t_test_HC','t_test_SZ','2_sample_t_test_HC_SZ'}
    condition_titles = {'All subjects','HC','SZ','HC - SZ', 't-test HC','t-test SZ','2-sample t-test HC SZ'}
    options.mode = 'clean_fncs'; %clean_fncs, spatial_fncs
    options.include_free = false
    options.title = false
end

%% load the groups
load("results/pca_reduced_data/BSNIP_groups.mat","groups");

if options.include_free
    network_config = 'network_config_free';
else
    network_config = 'network_config';
end

load(sprintf('resources/%s',network_config),'comp_network_names','idx_comp_select')
network_params.comps = (1:length(idx_comp_select))';
network_values = cellfun(@length, comp_network_names(:,2), 'UniformOutput', false);
network_params.network_values = [network_values{:}];
network_params.comp_network_names = comp_network_names;
network_params.idx_comp_select = idx_comp_select;

%% prepare data for the fncs

for c = 1:length(conditions)
    condition = conditions{c};
    maps = {};
    for j = 1:length(algo_names)
        fncs = load_fncs(algo_names{j},options.mode);
        maps{j} = compute_fnc(fncs,condition,groups);
    end
    CLim = compute_CLim(maps,condition,network_params,options);
    for j = 1:length(algo_names)
        % create and display the fnc
        img_path = strcat(['results/' algo_names{j} '/Postprocessed_figures_' algo_names{j} '/' options.mode '_' condition]);
        create_plot_and_save(maps{j},CLim,img_path,[algo_titles{j} ' ' condition_titles{c}],network_params,options)
    end    
end
end

function create_plot_and_save(FNC,CLim,img_path,titletext,network_params,options)

gH = figure('color',[0 0 0]+0.9); % 'WindowState', 'maximized'
set(gH, 'resize', 'on');
axesH = axes('parent', gH, 'units', 'normalized', 'position', [0.15, 0.15, 0.80, 0.80]);
I = icatb_plot_FNC_2(FNC,[-CLim, CLim],cellstr(num2str(network_params.idx_comp_select')),(1:length(network_params.comps)) , gH, [], axesH,network_params.network_values,network_params.comp_network_names(:,1),false);
colormap(whitejet(128));
set(gcf,'color','w');
cb = colorbar;       % récupère la colorbar courante
cb.FontSize = 30; 

% set title and save the fnc
if options.title
    title(titletext);
end
saveas(gcf,img_path,'png')
end


function CLim = compute_CLim(maps,condition,network_params,options)
CLim = 0;
for j = 1:length(maps)
    FNC = maps{j};    
    CLim = max(CLim,max(abs(FNC(:))));
end
if strcmpi(condition,'All_subjects') && strcmpi(options.mode,'spatial_fncs')
    ref_fnc_struct = load("results/ref_fnc.mat");
    ref_fnc_name = fieldnames(ref_fnc_struct);
    ref_fnc = ref_fnc_struct.(ref_fnc_name{1});
    ref_fnc(logical(eye(size(ref_fnc)))) = 0; 
    CLim = max(CLim,max(abs(ref_fnc(:))));
    img_path = 'results/ref_fnc';
    create_plot_and_save(ref_fnc,CLim,img_path,'References',network_params,options);
end
end

function fncs = load_fncs(algo_name,mode)

%% Load the individual fncs
fncs_struct = load(['results/' algo_name '/' mode '.mat']);
fncs_fields = fieldnames(fncs_struct);
fncs = fncs_struct.(fncs_fields{1});
fncs = icatb_r_to_z(fncs);
end


function FNC = compute_fnc(fncs,condition,network_params,groups)
if contains(condition,'t_test')
    switch condition
        case '2_sample_t_test_HC_SZ'
            [h_fnc,~,~,stats_fnc] = ttest2(permute(fncs(:,:,groups==0),[3,1,2]),permute(fncs(:,:,groups==1),[3,1,2]));
        case 't_test_HC'
            [h_fnc,~,~,stats_fnc] = ttest(permute(fncs(:,:,groups==0),[3,1,2]));
        case 't_test_SZ'
            [h_fnc,~,~,stats_fnc] = ttest(permute(fncs(:,:,groups==1),[3,1,2]));
        case 't_test_all'
            [h_fnc,~,~,stats_fnc] = ttest(permute(fncs,[3,1,2]));
        otherwise
            error('Unknown condition: %s', condition);
    end
    FNC = squeeze(stats_fnc.tstat);
    h_fnc = squeeze(h_fnc);
    h_fnc(isnan(h_fnc)) = 0;
%     disp(algo_name)
%     disp(sum(h_fnc,"all"))
    FNC(triu(h_fnc==0,1)) = 0;
else
    switch condition
        case 'All_subjects'
            subset = fncs;
        case 'HC'
            subset = fncs(:,:,groups==0);
        case 'SZ'
            subset = fncs(:,:,groups==1);
        case 'HC_minus_SZ'
            subset = fncs(:,:,groups==0) - fncs(:,:,groups==1);
        otherwise
            error('Unknown condition: %s', condition);
    end
    FNC = icatb_z_to_r(mean(subset, 3));
end    
FNC(logical(eye(size(FNC)))) = 0;
FNC = FNC(network_params.idx_comp_select,network_params.idx_comp_select);
end