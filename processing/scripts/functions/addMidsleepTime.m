function data = addMidsleepTime(data)
% ADDMIDSLEEPTIME Computes the midpoint between sleep onset and wake time.
%
%   data = addMidsleepTime(data)
%
%   For each participant, calculates the midsleep time as the sleep onset
%   time plus half the sleep duration. The result is stored as a POSIX
%   timestamp in milliseconds.
%
%   Input:
%       data - struct array with field sleepInfo containing:
%                 .sleepTime     - vector of sleep onset times (POSIX ms)
%                 .sleepDuration - vector of sleep durations (hours)
%
%   Output:
%       data - same struct with added field:
%                 .midSleepTime - vector of midsleep times (POSIX ms)

for i = 1:length(data)
    midSleepTime = [];
    if ~isempty(fieldnames(data(i).sleepInfo))
        sleepTime = data(i).sleepInfo.sleepTime;  % posix in ms
        sleepDuration = data(i).sleepInfo.sleepDuration;  % hours
        midSleepTime = sleepTime + sleepDuration/2*60*60*1000;  % posix in ms
    end
    data(i).midSleepTime = midSleepTime;
end
end

