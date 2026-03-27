function data = removeLongNights(data)
% REMOVELONGNIGHTS Filters out sleep entries with durations exceeding 12 hours.
%
%   data = removeLongNights(data)
%
%   For each participant, sets sleepDuration, sleepTime, and wakeTime to NaN
%   for any night where sleepDuration exceeds 12 hours.
%
%   Input:
%       data - struct array with field sleepInfo containing:
%                 .sleepDuration - vector of sleep durations (hours)
%                 .sleepTime     - vector of sleep onset times
%                 .wakeTime      - vector of wake times
%
%   Output:
%       data - same struct with nights >12h set to NaN in sleepDuration,
%              sleepTime, and wakeTime.

% print descriptives
disp('STATS BEFORE >12h REMOVAL')
oldTotalNonNan = printDescriptives(data);

% remove durations > 12 hours
tooLongNightsCount = nan(1,length(data));
for i = 1:length(data)
    mask = data(i).sleepInfo.sleepDuration > 12;
    tooLongNightsCount(i) = sum(mask);

    data(i).sleepInfo.sleepDuration(mask) = nan;
    data(i).sleepInfo.sleepTime(mask) = nan;
    data(i).sleepInfo.wakeTime(mask) = nan;
end

disp('STATS AFTER >12h REMOVAL')
newTotalNonNan = printDescriptives(data);

disp(['Removed ', num2str(oldTotalNonNan - newTotalNonNan), ' nights due to too few taps'])

end