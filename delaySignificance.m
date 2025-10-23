function delaySignificance(baseDir, runIdx, alpha)
    modelFile = dir(fullfile(baseDir,'mat_results',sprintf('run%03d',runIdx)));
    modelFile = modelFile(contains({modelFile.name}, 'dlag') & ~contains({modelFile.name}, 'cv'));
    if ~isempty(modelFile)
        filename = strsplit(modelFile(1).name,'_');
        best_within_dim_1 = str2double(filename{1,5});
        best_within_dim_2 = strsplit(filename{1,6},'.');
        best_within_dim_2 = str2double(best_within_dim_2{1,1});
        best_across_dim = runIdx;
        res = getModel_dlag(runIdx, best_across_dim, [best_within_dim_1, best_within_dim_2], ...
                        'baseDir', baseDir);
        seq = load(fullfile(modelFile(1).folder,'seq_data.mat'));
        seq = seq.seq;
        % 3a) Evaluate how significantly each set of across-group delays
        %     deviates from zero.

        % Save all bootstrap results to a file
        boot_fname = generate_inference_fname_dlag(runIdx, ...
                                                   'bootstrapResults', ...
                                                   best_across_dim, ...
                                                   [best_within_dim_1, best_within_dim_2], ...
                                                   'baseDir',baseDir);
        % alpha = 0.05; % Significance level
        if exist(boot_fname) ~= 2
            numBootstrap = 1000; % Number of bootstrap samples (the more the better)
            parallelize=true;
            numWorkers = 8;
            delaySig = bootstrapDelaySignificance(seq, ...
                                                  res.estParams, ...
                                                  numBootstrap, ...
                                                  'parallelize', parallelize, ...
                                                  'numWorkers', numWorkers);
            % Label each delay as ambiguous (0) or unambiguous (1)
            
            ambiguousIdxs = find(delaySig >= alpha);
            fprintf('Indexes of ambiguous delays: %s\n', num2str(ambiguousIdxs)); 
            save(boot_fname, 'delaySig');
        else
            fprintf('Bootstrap results already exist at %s. Skipping delay significance test.\n', boot_fname);
        end
    end
end