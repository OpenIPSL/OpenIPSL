within OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.GFM_GFL_IBR_PWM_Model.Functions;
impure function stepStates "Advance the DLL instance by one base sample, then read its states"
  input Instance dll "DLL instance";
  input Modelica.Units.SI.Time t "Simulation time handed to the DLL";
  input Real u[:] "The 12 scalar inputs in the DLL's order and units, as for step";
  input Integer ny "Number of scalar outputs to read (12)";
  input Integer nx "Number of states to read after the step (36, or 0 to read none)";
  output Real y[ny] "The 12 scalar outputs in the DLL's order and units, as for step";
  output Integer status "Status of step; if it is 0 or 1 and reading the states fails, the status of getStates";
  output Real x[nx] "States after the step: the states the next step starts from";
protected
  Integer statusStates "Status of getStates";
algorithm
  x := zeros(nx);
  (y, status) := step(dll, t, u, ny);
  if nx > 0 then
    (x, statusStates) := getStates(dll, nx);
    if statusStates <> 0 and (status == 0 or status == 1) then
      status := statusStates;
    end if;
  end if;
  annotation (Documentation(info="<html>
<p>
<a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.GFM_GFL_IBR_PWM_Model.Functions.step\">step</a>, then <a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.GFM_GFL_IBR_PWM_Model.Functions.getStates\">getStates</a>, in this order. Two function calls in one <code>when</code>-equation, one for the step and one for the states, would share no variable, so a tool could evaluate them in either order and record the states before the step; one algorithm fixes the order. With <code>nx = 0</code> it is <code>step</code>.
</p>
</html>"));
end stepStates;
