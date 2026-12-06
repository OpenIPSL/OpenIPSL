within OpenIPSL.Examples.LinearizationWithDelays;
model CompareDelayVariants "Time simulation of the two variants of the plant, fixed delay and Pade approximation, after the same load step"
  extends Modelica.Icons.Example;
  parameter Types.PerUnit dPstep=0.01 "Load step at bus LOAD (pu, system base)";
  parameter Types.Time tStep=1 "Time of the load step";
  PlantFixedDelay plantFixedDelay annotation (Placement(transformation(extent={{-10,20},{10,40}})));
  PlantPadeDelay plantPadeDelay annotation (Placement(transformation(extent={{-10,-40},{10,-20}})));
  Modelica.Blocks.Sources.Step loadStep(height=dPstep, startTime=tStep)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Modelica.Blocks.Math.Feedback dSPEED "SPEED of the Pade variant minus SPEED of the fixed-delay variant"
    annotation (Placement(transformation(extent={{50,50},{70,70}})));
  Modelica.Blocks.Math.Feedback dPMECH "PMECH of the Pade variant minus PMECH of the fixed-delay variant"
    annotation (Placement(transformation(extent={{50,10},{70,30}})));
  Modelica.Blocks.Math.Feedback dPELEC "PELEC of the Pade variant minus PELEC of the fixed-delay variant"
    annotation (Placement(transformation(extent={{50,-30},{70,-10}})));
equation
  connect(loadStep.y, plantFixedDelay.dP) annotation (Line(points={{-59,0},{-30,0},{-30,24},{-12,24}}, color={0,0,127}));
  connect(loadStep.y, plantPadeDelay.dP) annotation (Line(points={{-59,0},{-30,0},{-30,-36},{-12,-36}}, color={0,0,127}));
  connect(plantPadeDelay.SPEED, dSPEED.u1) annotation (Line(points={{11,-24},{30,-24},{30,60},{52,60}}, color={0,0,127}));
  connect(plantFixedDelay.SPEED, dSPEED.u2) annotation (Line(points={{11,36},{60,36},{60,52}}, color={0,0,127}));
  connect(plantPadeDelay.PMECH, dPMECH.u1) annotation (Line(points={{11,-26},{36,-26},{36,20},{52,20}}, color={0,0,127}));
  connect(plantFixedDelay.PMECH, dPMECH.u2) annotation (Line(points={{11,34},{44,34},{44,4},{60,4},{60,12}}, color={0,0,127}));
  connect(plantPadeDelay.PELEC, dPELEC.u1) annotation (Line(points={{11,-28},{40,-28},{40,-20},{52,-20}}, color={0,0,127}));
  connect(plantFixedDelay.PELEC, dPELEC.u2) annotation (Line(points={{11,32},{46,32},{46,-36},{60,-36},{60,-28}}, color={0,0,127}));
  annotation (experiment(StopTime=20, Interval=0.001, Tolerance=1e-06), Documentation(info="<html>
<p>
The first step of the application case: before a model variant is linearized, check in time simulation that it behaves
like the model it stands for.
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantFixedDelay\">PlantFixedDelay</a> (the transport
lag of GGOV1 as an exact delay) and
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a> (its Pade
approximation) receive the same load step of <code>dPstep = 0.01</code> pu at <code>tStep = 1</code> s.
</p>
<p>Simulate for 20 s and plot:</p>
<ul>
<li><code>plantFixedDelay.PMECH</code> and <code>plantPadeDelay.PMECH</code>, with their difference <code>dPMECH.y</code>;</li>
<li><code>plantFixedDelay.SPEED</code> and <code>plantPadeDelay.SPEED</code>, with their difference <code>dSPEED.y</code>;</li>
<li><code>plantFixedDelay.PELEC</code> and <code>plantPadeDelay.PELEC</code>, with their difference <code>dPELEC.y</code>.</li>
</ul>
<p>
The Pade approximation follows the delayed signal closely but not exactly: a second order approximation of a 0.5 s delay
is accurate for slow signals and departs from the delay for signals with a period close to the delay itself.
The <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a> gives the differences measured in
each tool.
</p>
</html>"));
end CompareDelayVariants;
