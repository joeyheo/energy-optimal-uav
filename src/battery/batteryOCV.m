function [Voc, outOfRange] = batteryOCV(soc, p)
%BATTERYOCV Pack open-circuit voltage as a function of state of charge.
%   [Voc, outOfRange] = batteryOCV(soc, p) interpolates the per-cell OCV
%   table p.battery.ocvSoc / p.battery.ocvCell with shape-preserving PCHIP
%   (monotone for monotone data) and multiplies by p.battery.nSeries.
%   SOC outside [0, 1] is clamped and flagged in outOfRange.

outOfRange = soc < 0 | soc > 1;
s   = min(1, max(0, soc));
Voc = p.battery.nSeries .* interp1(p.battery.ocvSoc, p.battery.ocvCell, s, 'pchip');
end
