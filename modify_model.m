model = "autogen_simple_model"; 
if bdIsLoaded(model);close_system(model, 0); end
open_system(model);
load_system(model);

open_system(model);
sim(model);
set_param(model + "/Constant1", "Value", "5");
set_param(model + "/Constant2", "Value", "3");
sim(model);
