function edgeTS(TS, outputFN)
%
% An application of edge connectivity as proposed in 
% "Living on the Edge: network neuroscience beyond the nodes"
% https://doi.org/10.1016/j.tics.2023.08.009
% 
% % Procedure:
%   1. Zscore Nodal Time series data
%   2. For every edge (pair of nodes) create edge ts. dot product of nodal TS
%   3. Take each time point , square values in eges TS, sum them, sqrt the sum
% 
% % Inputs: 
%           TS - 2D matrix, formatted as [Node x Time]. 
%           outputFN - csv file to save the edge time series data.
%
% % Release:  
%   Oct 20, 2025 
%
% %  Warning: This code is provided "as is"
%             Use at your own risk


    
    % zscore data
    TS_Z = zscore(TS')';    
    
    % create edge ts
    N = size(TS,1);
    Ne =  N*(N-1)/2;
    edgeTS = zeros(Ne, size(TS,2));
    
    count = 1;
    for x = 1:N
        for y = x+1:N
            edgeTS(count,:) = TS_Z(x,:) .* TS_Z(y,:);
            count = count + 1;
        end
    end
    
    
    % Root Sum Square 
    
    for x = 1:size(TS,2)
        vals = edgeTS(:,x);
        % square them
        vals = vals .^ 2;
        % sum them
        vals = sum(vals);
        % sqrt them
        vals = sqrt(vals);
    end
    
    writematrix(vals, outputFN);
    






