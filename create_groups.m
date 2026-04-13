%% create groups
% 
load('results/pca_reduced_data/june_ica_parameter_info.mat')
load('resources/sub_info_BSNIP_allPR.mat')
files = sesInfo.inputFiles;
analysis_ID = cell2mat(analysis_ID);
idx = zeros(98,1);
groups = squeeze(zeros(98,1));
for i=1:98
    id = files(i).name(1,105:113);
    for j = 1:1175
        if strcmp(id,analysis_ID(j,:))
            idx(i,1) = j;
        end
    end
    if strcmp(analysis_diagnosis(idx(i,1),1),'SZP')
        groups(i) =  1;
    end
end
save('results/pca_reduced_data/BSNIP_groups.mat','groups');