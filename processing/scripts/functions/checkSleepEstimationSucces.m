function results = checkSleepEstimationSucces(data)
% CHECKSLEEPESTIMATIONSUCCES Counts participants with no valid sleep data.
%
%   results = checkSleepEstimationSucces(data)
%
%   Returns the number of participants whose sleepDuration vector is
%   entirely NaN, indicating that sleep estimation yielded no usable data.
%
%   Input:
%       data - struct array with field sleepInfo containing:
%                 .sleepDuration - vector of sleep durations
%
%   Output:
%       results - scalar count of participants with all-NaN sleepDuration.

allnan = [];

for i = 1:length(data)
    flag = all(isnan(data(i).sleepInfo.sleepDuration(:)));
    allnan(i) = flag;
end

results = sum(allnan);