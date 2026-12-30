within OpenIPSL.Examples.LinearizationWithDelays;
model PlantFixedDelay "Plant with the transport lag of GGOV1 as a fixed delay: the reference in time simulation, without a finite-dimensional linear model"
  extends BaseClasses.PartialPlant(final delay=OpenIPSL.Types.DelayType.FixedDelay);
  annotation (experiment(StopTime=20, Interval=0.001, Tolerance=1e-06), Documentation(info="<html>
<p>
The plant of <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.BaseClasses.PartialPlant\">PartialPlant</a>
with the transport lag <code>Teng</code> of the governor's turbine as a fixed delay, <code>delay(u, Teng)</code>.
</p>
<p>
This variant is the reference in time simulation. A fixed delay is linear in itself, <code>dy(t) = du(t - Teng)</code>,
but it has no finite-dimensional state-space form: no matrices <code>A</code>, <code>B</code>, <code>C</code>,
<code>D</code> represent it, and these are what the tools return. Linearizing it fails in Dymola, and in OpenModelica and System Modeler it returns a state matrix that does not
describe the delay (see <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a>).
Linearize <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a> instead.
</p>
<p>
Simulated on its own the input <code>dP</code> is zero and the plant stays at its operating point.
</p>
</html>"),
    Diagram(graphics={Text(
          extent={{-140,140},{140,118}},
          textColor={0,0,0},
          fontName="monospace",
          textString="Note: see modifier in text layer
final delay=OpenIPSL.Types.DelayType.FixedDelay",
          horizontalAlignment=TextAlignment.Left)}),
    Icon(graphics={Text(
          extent={{-122,100},{118,-100}},
          textColor={0,0,255},
          textString="Fixed delay"), Ellipse(
          extent={{-140,140},{140,-138}},
          lineThickness=1,
          lineColor={0,0,255})}));
end PlantFixedDelay;
