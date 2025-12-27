function build_model()

    model = "autogen_model";

    %new model - delete existing slx to get rid of the warning
    modelFile = fullfile(pwd, model + ".slx");
    % Delete the file on disk if it exists
    if isfile(modelFile); delete(modelFile);end
    if bdIsLoaded(model); delete_system(model); end

    new_system(model);
    open_system(model);

    add_block("simulink/Sources/Sine Wave", model + "/Sine");
    add_block("simulink/Math Operations/Gain", model + "/Gain", "Gain", "2");
    add_block("simulink/Sinks/Display", model + "/Display");

    add_line(model, "Sine/1", "Gain/1");
    add_line(model, "Gain/1", "Display/1");

    add_block("simulink/Sources/Constant", model + "/Constant1");
    add_block("simulink/Sources/Constant", model + "/Constant2");
    add_block("simulink/Math Operations/Add", model + "/Sum");
    add_block("simulink/Sinks/Display", model + "/Display2");

    add_line(model, "Constant1/1", "Sum/1");
    add_line(model, "Constant2/1", "Sum/2");
    add_line(model, "Sum/1", "Display2/1");

    Simulink.BlockDiagram.arrangeSystem(model);
    sim(model);
    save_system(model);

end