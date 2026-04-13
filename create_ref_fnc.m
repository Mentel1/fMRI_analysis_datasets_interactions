%% save the refs fnc

load('results/ref_signals.mat','ref_signals')
refs_FNC = corr(ref_signals');
save('results/ref_fnc','refs_FNC');