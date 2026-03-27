function data = addDaylightHours(data)
% ADDDAYLIGHTHOURS Adds the calculated daylight hours for each entry
% in the input data structure based on the 'sleepInfo' field.
%
% This function iterates through the input data structure, checks if 
% there is a 'sleepInfo' field for each entry, and for each 'dayBeforeSleep'
% value, calculates the corresponding daylight hours using the 
% 'getDaylightHoursFormula' function. The calculated daylight hours are 
% stored in the 'daylightHours' field of the corresponding structure.
%
% If the 'sleepInfo' field is empty or not present, the function assigns 
% NaN to the 'daylightHours' field for that entry.
%
% Syntax:
%   data = addDaylightHours(data)
%
% Inputs:
%   data - A structure array, where each element contains a 'sleepInfo' 
%          field with the 'dayBeforeSleep' values.
%
% Outputs:
%   data - The input structure array, updated with 'daylightHours' 
%          for each entry.

for i = 1:length(data)
    disp(['Current iteration: ', num2str(i)]);
    if ~isempty(fieldnames(data(i).sleepInfo))
%         data(i).daylightHours = getDaylightHours(data(i).sleepInfo.dayBeforeSleep(1),data(i).sleepInfo.dayBeforeSleep(end));
        for j = 1:length(data(i).sleepInfo.dayBeforeSleep)
            data(i).daylightHours(j) = getDaylightHours(data(i).sleepInfo.dayBeforeSleep(j));
        end
    else
        data(i).daylightHours = nan;
    end
end
end

