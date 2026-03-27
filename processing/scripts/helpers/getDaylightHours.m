function daylightHours = getDaylightHours(timestamp)
% GETDAYLIGHTHOURS calculates the number of daylight hours for a 
% given timestamp based on the geographical center of The Netherlands.
% The calculation uses the solar equations described by NOAA in the 
% document: "Solar Geometry and Solar Radiation".
% 
% For more details, refer to: https://gml.noaa.gov/grad/solcalc/solareqns.PDF.
%
% Syntax:
%   daylightHours = getDaylightHoursFormula(timestamp)
%
% Inputs:
%   timestamp - The POSIX timestamp (milliseconds) for which daylight 
%               hours are calculated.
%
% Outputs:
%   daylightHours - The number of daylight hours (duration in hours).
%
% Example:
%   daylightHours = getDaylightHoursFormula(1617024000000); % Sample timestamp

% Take longitude and latitude of geographical center of The Netherlands
latitude = 52.101042008971184*pi/180; 
longitude = 5.646367713606061*pi/180;

% Convert POSIX timestamp to UTC datetime
datetime_input = datetime(timestamp/1000, 'ConvertFrom', 'posixtime', 'TimeZone', 'UTC');

% Get time in years, days, hours
current_year = year(datetime_input);
day_of_year = day(datetime_input, 'dayofyear');
hour_of_day = hour(datetime_input);

% Leap year?
if mod(current_year, 4) == 0 && (mod(current_year, 100) ~= 0 || mod(current_year, 400) == 0)
    dividebydays = 366;
else
    dividebydays = 365;
end

% Get fractional year
fractionalYear = 2*pi/dividebydays*(day_of_year-1+(hour_of_day-12)/24);

% Estimate equation of time and solar declination angle (radians)
eqtime = 229.18*(0.000075+0.001868*cos(fractionalYear)-0.032077*sin(fractionalYear)-0.014615*cos(2*fractionalYear)-0.040849*sin(2*fractionalYear));
decl = 0.006918 - 0.399912*cos(fractionalYear) + 0.070257*sin(fractionalYear) - 0.006758*cos(2*fractionalYear) + 0.000907*sin(2*fractionalYear) - 0.002697*cos(3*fractionalYear) + 0.00148*sin(3*fractionalYear);

% Estimate hour angle
hourAngle = acos(cos(90.833*pi/180)/(cos(latitude)*cos(decl))-tan(latitude)*tan(decl));

% Estimate sunrise and sunset
sunrise = 720 - 4*(longitude*180/pi+hourAngle*180/pi)-eqtime;
sunset = 720 - 4*(longitude*180/pi-hourAngle*180/pi)-eqtime;

sunrise_time = datetime(current_year, 1, 1) + days(day_of_year - 1) + minutes(sunrise);
sunset_time = datetime(current_year, 1, 1) + days(day_of_year - 1) + minutes(sunset);

% Calculate daylight hours
daylightHours = hours(sunset_time - sunrise_time);

end
