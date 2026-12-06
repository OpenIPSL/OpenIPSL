within OpenIPSL.Examples.LinearizationWithDelays;
model LinearVsNonlinear "The linear model of PlantPadeDelay against the two nonlinear plants, after the same load step"
  extends Modelica.Icons.Example;
  parameter Types.PerUnit dPstep=0.01 "Load step at bus LOAD (pu, system base)";
  parameter Types.Time tStep=1 "Time of the load step";
  replaceable parameter Data.PlantPadeDelayLinear linearData constrainedby Data.LinearModel
    "Linear model of the plant (from the linearization of PlantPadeDelay)"
    annotation (choicesAllMatching=true, Placement(transformation(extent={{-80,60},{-60,80}})));
  PlantFixedDelay plantFixedDelay annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  PlantPadeDelay plantPadeDelay annotation (Placement(transformation(extent={{-10,0},{10,20}})));
  Modelica.Blocks.Continuous.StateSpace linearPlant(
    A=linearData.A,
    B=linearData.B,
    C=linearData.C,
    D=linearData.D,
    initType=Modelica.Blocks.Types.Init.InitialState) "Linear model: deviations from the operating point"
    annotation (Placement(transformation(extent={{-10,-50},{10,-30}})));
  Modelica.Blocks.Sources.Step loadStep(height=dPstep, startTime=tStep)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Modelica.Blocks.Math.Add yLinear[3] "Output of the linear model: operating point plus deviation (SPEED, PMECH, PELEC)"
    annotation (Placement(transformation(extent={{40,-56},{60,-36}})));
  Modelica.Blocks.Sources.Constant y0[3](k=y0Values) "Outputs of the plant at the operating point"
    annotation (Placement(transformation(extent={{0,-90},{20,-70}})));
protected
  parameter Real y0Values[3](each fixed=false) "Outputs of the plant at the operating point (SPEED, PMECH, PELEC)";
  parameter Integer iy[3]={Functions.indexOf(linearData.yNames, "SPEED"), Functions.indexOf(linearData.yNames, "PMECH"),
    Functions.indexOf(linearData.yNames, "PELEC")}
    "Positions of SPEED, PMECH and PELEC among the outputs of the linear model, whose order depends on the tool"
    annotation (Evaluate=true);
initial equation
  y0Values = {plantPadeDelay.SPEED, plantPadeDelay.PMECH, plantPadeDelay.PELEC};
equation
  connect(loadStep.y, plantFixedDelay.dP) annotation (Line(points={{-59,0},{-30,0},{-30,44},{-12,44}}, color={0,0,127}));
  connect(loadStep.y, plantPadeDelay.dP) annotation (Line(points={{-59,0},{-30,0},{-30,4},{-12,4}}, color={0,0,127}));
  connect(loadStep.y, linearPlant.u[1]) annotation (Line(points={{-59,0},{-30,0},{-30,-40},{-12,-40}}, color={0,0,127}));
  yLinear.u1 = linearPlant.y[iy] "The outputs of the linear model in the order SPEED, PMECH, PELEC";
  connect(y0.y, yLinear.u2) annotation (Line(points={{21,-80},{30,-80},{30,-52},{38,-52}}, color={0,0,127}));
  annotation (experiment(StopTime=20, Interval=0.001, Tolerance=1e-06), Documentation(info="<html>
<p>
The second step of the application case: the response of the linear model, obtained by linearizing
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a> at its operating
point, compared with the responses of the two nonlinear plants to the same load step (<code>dPstep = 0.01</code> pu at
<code>tStep = 1</code> s).
</p>
<p>
The linear model <code>linearPlant</code> is a
<a href=\"modelica://Modelica.Blocks.Continuous.StateSpace\">StateSpace</a> block with the matrices of the record
<code>linearData</code> (by default
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.PlantPadeDelayLinear\">Data.PlantPadeDelayLinear</a>).
Its states and outputs are deviations from the operating point, so the outputs of the nonlinear plant at the operating
point (<code>y0Values</code>, computed at initialization) are added back: <code>yLinear[i].y</code> is directly comparable
with the outputs of the plants.
</p>
<p>Simulate for 20 s and plot:</p>
<ul>
<li><code>plantFixedDelay.SPEED</code>, <code>plantPadeDelay.SPEED</code> and <code>yLinear[1].y</code>;</li>
<li><code>plantFixedDelay.PMECH</code>, <code>plantPadeDelay.PMECH</code> and <code>yLinear[2].y</code>;</li>
<li><code>plantFixedDelay.PELEC</code>, <code>plantPadeDelay.PELEC</code> and <code>yLinear[3].y</code>.</li>
</ul>
<p>
For a small step the linear model reproduces the response of <code>plantPadeDelay</code>; the difference between these two
is what linearization neglects, while the difference between <code>plantPadeDelay</code> and <code>plantFixedDelay</code>
is the error of the Pade approximation. The linear model holds only near the operating point: the largest difference
between <code>yLinear[2].y</code> and <code>plantPadeDelay.PMECH</code>, relative to the swing of PMECH, grows with the
step (measured in Dymola 2026x):
</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th><code>dPstep</code> (pu)</th><th>0.01</th><th>0.1</th><th>0.3</th><th>0.5</th><th>1.0</th></tr>
<tr><td>Largest difference / swing of PMECH</td><td>0.02 %</td><td>0.15 %</td><td>0.8 %</td><td>2.2 %</td><td>9.1 %</td></tr>
</table>
<p>
To use a linear model obtained with another tool or at another operating point, replace <code>linearData</code> with a
record that extends <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.LinearModel\">Data.LinearModel</a>
(see the <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a>).
</p>
</html>"));
end LinearVsNonlinear;
