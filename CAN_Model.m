models = ["CAN_Tx", "CAN_Rx"];
CANTx = models(1);
CANRx = models(2);

%==========================================================================
%sources
constant = "simulink/Sources/Constant";
gain = "simulink/Math Operations/Gain";
sum = "simulink/Math Operations/Sum";
cast = "simulink/Signal Attributes/Data Type Conversion";
min = "simulink/Math perations/MinMax";
mask = "simulink/Logic and Bit Operations/Bitwise Operator";
shift = "simulink/Logic and Bit Operations/Shift Arithmetic";
display = "simulink/Sinks/Display";
%==========================================================================

%create 2 new models - Tx and Rx
for m = models
    if bdIsLoaded(m); close_system(m, 0); end
    if isfile(m + ".slx"); delete(m + ".slx"); end
    new_system(m);
    %open_system(m);
end

open_system(CANTx);

%Tx
%==========================================================================
%Positions
y = 50;
spacing = 50;
xC1 = 50; %constant
xGain = xC1 + spacing + 20; %gain
xOffset = xGain + spacing; %constant for sum
xSum = xOffset + spacing; %sum
xUint16 = xSum + spacing; %Uint16
xC2 = xUint16 + spacing; %second constant
xMin = xC2 + spacing; %Min
xMask = xMin + spacing; %Mask - for both
xShift = xMask + spacing; %shift

w = 30;
h = 30;

%blocks
add_block(constant, CANTx + "/Value", "Position", [xC1 y xC1+w y+h]);
add_block(gain, CANTx + "/Gain", "Position", [xGain, y xGain+w y+h]);
add_block(constant, CANTx + "/Offset", "Position", [xOffset, y+40, xOffset+w, y+40+h]);
add_block(sum, CANTx + "/Sum", "Position", [xSum y, xSum+w-10 y+h-10]);
add_block(cast, CANTx + "/Uint16", ...
    "OutDataTypeStr", "uint16",...
    "Position", [xUint16 y xUint16+w y+h-10]);
add_block(min, CANTx + "/Min", ...
    "Function", "Min",...
    "Inputs", "2",...
    "Position", [xMin y xMin+w y+h]);
add_block(constant, CANTx + "/Min_val", "Position", [xC2 y+40 xC2+w y+40+h]);

%connection
add_line(CANTx, "Value/1", "Gain/1", "autorouting", "on");
add_line(CANTx, "Gain/1", "Sum/1", "autorouting", "on");
add_line(CANTx, "Offset/1", "Sum/2", "autorouting", "on");
add_line(CANTx, "Sum/1", "Uint16/1", "autorouting", "on");
add_line(CANTx, "Uint16/1", "Min/1", "autorouting", "on");
add_line(CANTx, "Min_val/1", "Min/2", "autorouting", "on");

%==========================================================================
