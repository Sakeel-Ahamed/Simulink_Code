function build_model()

    model = "autogen_model";

    %new model - delete existing slx to get rid of the warning
    modelFile = fullfile(pwd, model + ".slx");
    if isfile(modelFile); delete(modelFile); end
    if bdIsLoaded(model); close_system(model); end

    % new model
    new_system(model);
    open_system(model);

    file = fullfile(pwd, "excel_sheet.xlsx");
    defaulSheet = readtable(file);
    valCANGain = readtable(file, "Sheet", "CANGain");
    val = defaulSheet;
    N = height(val);

    % Layout numbers (pixels)
    xC = 50; wC = 30; hC = 30;
    xAdd = 150; wAdd = 30; hAdd = 30;
    xDisp = 250; wDisp = 50; hDisp = 30;
   

    y0 = 50;       % start y
    yStep = 120;    % vertical spacing between each chain

    for i = 1:N
        
        y = y0 + (i-1) * yStep;

        add_block("simulink/Sources/Constant", model + "/Constant1_" + i, "Position", [xC y xC+wC y+hC]);
        add_block("simulink/Sources/Constant", model + "/Constant2_" + i, "Position", [xC y+55 xC+wC y+55+hC]);
        add_block("simulink/Math Operations/Add", model + "/Sum_" + i, "Position",    [xAdd y+25 xAdd+wAdd y+25+hAdd]);  
        add_block("simulink/Sinks/Display", model + "/Display_" + i, "Position",      [xDisp y+25+5 xDisp+wDisp y+25+5+hDisp]);
    
        add_line(model, "Constant1_" + i + "/1", "Sum_" + i + "/1", "autorouting", "on");
        add_line(model, "Constant2_" + i + "/1", "Sum_" + i + "/2", "autorouting", "on");
        add_line(model, "Sum_" + i + "/1", "Display_" + i + "/1", "autorouting", "on");


        c1 = val.constant1(i);
        c2 = val.constant2(i);
        set_param(model + "/Constant1_" + i, "Value", num2str(c1));
        set_param(model + "/Constant2_" + i, "Value", num2str(c2));
    end

    sim(model);
    save_system(model);

end