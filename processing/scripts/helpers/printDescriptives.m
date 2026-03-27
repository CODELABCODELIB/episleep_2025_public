function totalNights = printDescriptives(data)
% PRINTDESCRIPTIVES Displays summary statistics of sleep data and returns
% the total number of valid nights.
%
%   totalNights = printDescriptives(data)
%
%   Prints participant count, total and median night counts (with IQR),
%   number of participants with at least one valid sleep duration, and
%   total and median non-NaN night counts (with IQR).
%
%   Input:
%       data - struct array with field sleepInfo containing:
%                 .sleepDuration - vector of sleep durations (hours, may contain NaN)
%
%   Output:
%       totalNights - total number of non-NaN sleep duration entries across
%                     all participants.

nightCount = nan(1,length(data));
nightCountNotNan = nan(1,length(data));
for i = 1:length(data)
    nightCount(i) = length(data(i).sleepInfo.sleepDuration);
    nightCountNotNan(i) = sum(~isnan(data(i).sleepInfo.sleepDuration));
end

nightCountNotNanAtLeastOne = nightCountNotNan(nightCountNotNan > 0);


disp(['total participants: ', num2str(length(data))])
disp(['total nights: ', num2str(sum(nightCount)), ', median ', num2str(median(nightCount)), ...
    ' (IQR ', num2str(prctile(nightCount,25)), ' to ', num2str(prctile(nightCount,75)), ')'])

disp(['total participants with 1 or more sleep duration: ', num2str(length(nightCountNotNanAtLeastOne))])
disp(['total nights not nan: ', num2str(sum(nightCountNotNan)), ', median ', num2str(median(nightCountNotNanAtLeastOne)), ...
    ' (IQR ', num2str(prctile(nightCountNotNanAtLeastOne,25)), ' to ', num2str(prctile(nightCountNotNanAtLeastOne,75)), ')'])

totalNights = sum(nightCountNotNan);
end
