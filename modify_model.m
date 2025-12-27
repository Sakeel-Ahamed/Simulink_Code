model = "autogen_model"; 
file = fullfile(pwd, "excel_sheet.xlsx");

if bdIsLoaded(model);close_system(model, 0); end
open_system(model);
load_system(model);

val = readtable(file);
c1 = val.constant1(1);
c2 = val.constant2(1);
set_param(model + "/Constant1_1", "Value", num2str(c1));
set_param(model + "/Constant2_1", "Value", num2str(c2));
sim(model);