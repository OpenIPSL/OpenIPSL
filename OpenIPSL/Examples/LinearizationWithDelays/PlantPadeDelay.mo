within OpenIPSL.Examples.LinearizationWithDelays;
model PlantPadeDelay "Plant with the transport lag of GGOV1 as a Pade approximation: the model to linearize"
  extends BaseClasses.PartialPlant(final delay=OpenIPSL.Types.DelayType.PadeDelay);
  annotation (experiment(StopTime=20, Interval=0.001, Tolerance=1e-06), Documentation(info="<html>
<p>
The plant of <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.BaseClasses.PartialPlant\">PartialPlant</a>
with the transport lag <code>Teng</code> of the governor's turbine replaced by a second order Pade approximation
(<a href=\"modelica://Modelica.Blocks.Nonlinear.PadeDelay\">Modelica.Blocks.Nonlinear.PadeDelay</a>, n = m = 2).
</p>
<p>
This is the model to linearize, with input <code>dP</code> and outputs <code>SPEED</code>, <code>PMECH</code> and
<code>PELEC</code>. The <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a> explains how,
in each tool. The linear model obtained at the operating point is stored in
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.PlantPadeDelayLinear\">Data.PlantPadeDelayLinear</a>.
</p>
<p>
Simulated on its own the input <code>dP</code> is zero and the plant stays at its operating point.
</p>
</html>"),
    Diagram(graphics={Text(
          extent={{-140,140},{140,118}},
          textColor={238,46,47},
          fontName="monospace",
          horizontalAlignment=TextAlignment.Left,
          textString="Note: see modifier in text layer
final delay=OpenIPSL.Types.DelayType.PadeDelay")}),
    Icon(graphics={Text(
          extent={{-118,100},{122,-100}},
          textColor={238,46,47},
          textString="Pade delay"), Ellipse(
          extent={{-140,140},{140,-140}},
          lineColor={238,46,47},
          lineThickness=1)}));
end PlantPadeDelay;
