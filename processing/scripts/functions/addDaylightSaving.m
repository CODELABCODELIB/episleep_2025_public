function data = addDaylightSaving(data)
% ADDDAYLIGHTSAVING Flags days within one week of a daylight saving time transition.
%
%   data = addDaylightSaving(data)
%
%   For each participant, determines DST status for each day using the
%   'Europe/Amsterdam' timezone. Adds two logical vectors indicating
%   whether each day falls within 7 days after a DST onset (clocks forward)
%   or a DST reversal (clocks back).
%
%   Input:
%       data - struct array with field sleepInfo containing:
%                 .dayBeforeSleep - vector of POSIX timestamps (ms)
%
%   Output:
%       data - same struct with added fields:
%                 .daylightSavingOnsetWithin1Week    - logical vector, true
%                   for days within 1 week after clocks moved forward
%                 .daylightSavingReversalWithin1Week  - logical vector, true
%                   for days within 1 week after clocks moved back

for i = 1:length(data)
    daylightSaving = [];
    if ~isempty(fieldnames(data(i).sleepInfo))
        dt = datetime(data(i).sleepInfo.dayBeforeSleep/1000, 'ConvertFrom', 'posixtime', 'TimeZone', 'Europe/Amsterdam');
        daylightSaving = [daylightSaving, isdst(dt)];
        daylightSavingSwitch = [diff(daylightSaving), 0];  % each element tells whether DST switches the following night
        daylightSavingOnsetWithin1Week = movmean(daylightSavingSwitch,[6, 0]) > 0;
        daylightSavingReversalWithin1Week = movmean(daylightSavingSwitch,[6, 0]) < 0;
    end
    data(i).daylightSavingOnsetWithin1Week = daylightSavingOnsetWithin1Week;
    data(i).daylightSavingReversalWithin1Week = daylightSavingReversalWithin1Week;
end
end

