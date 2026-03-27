function data = addAge(data)
% ADDAGE Adds an "Age" field to the structure array based on the "DoB" and 
% "sleepInfo.dayBeforeSleep" fields.
%
%   data = addAge(data) calculates the age of each entry in the input 
%   structure array 'data' by using the date of birth (DoB) and the date of 
%   each sleep value in 'sleepInfo.dayBeforeSleep'.
%
%   Input:
%   - data: A structure array, where each element contains the field 
%     'sleepInfo' with 'dayBeforeSleep' and 'DoB' (date of birth).
%
%   Output:
%   - data: The original structure array with an additional field 'Age' 
%     representing the calculated age in years for each element.

for i = 1:length(data)
    age = [];
    if ~isempty(fieldnames(data(i).sleepInfo))
        sleepDates = datetime(data(i).sleepInfo.dayBeforeSleep / 1000, 'ConvertFrom', 'posixtime', 'TimeZone','UTC');
        age = sleepDates - data(i).DoB;
        age = days(age)/365.25;
    end
    data(i).Age = age;
end
end

