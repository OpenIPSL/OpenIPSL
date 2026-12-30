within OpenIPSL.Examples.LinearizationWithDelays.BaseClasses;
block OutputsByName "Puts the outputs of a linear model in a given order, picking them by their names"
  extends Modelica.Blocks.Interfaces.MIMO(final nin=size(inNames, 1), final nout=size(outNames, 1));
  parameter String inNames[:] "Names of the inputs u, in their order (yNames of the linear model)";
  parameter String outNames[:]={"SPEED", "PMECH", "PELEC"} "Names of the outputs y, in the order wanted";
protected
  parameter Integer index[nout]={Functions.indexOf(inNames, outNames[i]) for i in 1:nout}
    "Position of each output among the inputs"
    annotation (Evaluate=true);
equation
  y = u[index] "Output i is the input named outNames[i]";
  annotation (Icon(graphics={Text(
          extent={{-90,40},{90,-40}},
          textColor={0,0,127},
          textString="by name")}), Documentation(info="<html>
<p>
The tools do not order the outputs of a linearized model in the same way: Dymola keeps the order of their declaration,
OpenModelica and System Modeler sort them by name. This block puts them in the order <code>outNames</code>, picking each
by its name in <code>inNames</code> with
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.indexOf\">Functions.indexOf</a>, so that a linear
model written by any of the tools can be compared with the nonlinear plant.
</p>
</html>"));
end OutputsByName;
