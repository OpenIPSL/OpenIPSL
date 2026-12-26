within OpenIPSL.Examples.LinearizationWithDelays;
model LinearVsNonlinearDeadband "The plant with a governor deadband against the linear models with and without the deadband, after the same load step"
  extends Modelica.Icons.Example;
  parameter Types.PerUnit dPstep=0.3 "Load step at bus LOAD (pu, system base)";
  parameter Types.Time tStep=1 "Time of the load step";
  parameter Types.PerUnit db=0.0006 "Deadband of the governor (greater than 0)";
  parameter Types.Time samplePeriod=0.01 "Sample period of the largest values";
  replaceable parameter Data.PlantDeadbandLinear dataDeadband constrainedby Data.LinearModel
    "Linear model of the plant with a deadband, the same for every db greater than 0"
    annotation (choicesAllMatching=true, Placement(transformation(extent={{-90,70},{-70,90}})));
  replaceable parameter Data.PlantPadeDelayLinear dataNoDeadband constrainedby Data.LinearModel
    "Linear model of the plant without a deadband"
    annotation (choicesAllMatching=true, Placement(transformation(extent={{-50,70},{-30,90}})));
  Modelica.Blocks.Sources.Step loadStep(height=dPstep, startTime=tStep)
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  PlantPadeDelay plant(gGOV1(db=db)) "Nonlinear plant with the deadband"
    annotation (Placement(transformation(extent={{-20,20},{20,60}})));
  Modelica.Blocks.Continuous.StateSpace linDeadband(
    A=dataDeadband.A,
    B=dataDeadband.B,
    C=dataDeadband.C,
    D=dataDeadband.D,
    initType=Modelica.Blocks.Types.Init.InitialState) "Linear model with the deadband: deviations from the operating point"
    annotation (Placement(transformation(extent={{-20,-30},{0,-10}})));
  Modelica.Blocks.Continuous.StateSpace linNoDeadband(
    A=dataNoDeadband.A,
    B=dataNoDeadband.B,
    C=dataNoDeadband.C,
    D=dataNoDeadband.D,
    initType=Modelica.Blocks.Types.Init.InitialState) "Linear model without the deadband: deviations from the operating point"
    annotation (Placement(transformation(extent={{-20,-70},{0,-50}})));
  BaseClasses.OutputsByName yDeadband(inNames=dataDeadband.yNames, outNames={"SPEED", "PMECH", "PELEC"})
    "Deviations of SPEED, PMECH and PELEC in the linear model with the deadband"
    annotation (Placement(transformation(extent={{40,-30},{60,-10}})));
  BaseClasses.OutputsByName yNoDeadband(inNames=dataNoDeadband.yNames, outNames={"SPEED", "PMECH", "PELEC"})
    "Deviations of SPEED, PMECH and PELEC in the linear model without the deadband"
    annotation (Placement(transformation(extent={{40,-70},{60,-50}})));
  Real yNonlinear[3] "Deviations of SPEED, PMECH and PELEC of the nonlinear plant from the operating point";
  discrete Types.PerUnit largestSpeed(start=0, fixed=true) "Largest speed deviation of the nonlinear plant so far";
  Real errorDeadband "Largest SPEED difference of the linear model with the deadband, relative to the swing of SPEED";
  Real errorNoDeadband "Largest SPEED difference of the linear model without the deadband, relative to the swing of SPEED";
  Real ratioPMECH "Swing of PMECH of the nonlinear plant, relative to that of the linear model without the deadband";
protected
  parameter Real y0Values[3](each fixed=false) "Outputs of the plant at the operating point (SPEED, PMECH, PELEC)";
  discrete Real yMax[3](each start=0, each fixed=true) "Largest deviations so far: SPEED and PMECH of the plant, PMECH of the linear model without the deadband";
  discrete Real yMin[3](each start=0, each fixed=true) "Smallest deviations so far, of the same signals";
  discrete Real dMax[2](each start=0, each fixed=true) "Largest SPEED differences so far, with and without the deadband";
initial equation
  y0Values = {plant.SPEED, plant.PMECH, plant.PELEC};
equation
  yNonlinear = {plant.SPEED, plant.PMECH, plant.PELEC} - y0Values;
  when sample(samplePeriod, samplePeriod) then
    yMax = {max(pre(yMax[1]), yNonlinear[1]), max(pre(yMax[2]), yNonlinear[2]), max(pre(yMax[3]), yNoDeadband.y[2])};
    yMin = {min(pre(yMin[1]), yNonlinear[1]), min(pre(yMin[2]), yNonlinear[2]), min(pre(yMin[3]), yNoDeadband.y[2])};
    dMax = {max(pre(dMax[1]), abs(yNonlinear[1] - yDeadband.y[1])), max(pre(dMax[2]), abs(yNonlinear[1] - yNoDeadband.y[1]))};
    largestSpeed = max(yMax[1], -yMin[1]);
  end when;
  errorDeadband = if time > tStep + samplePeriod then dMax[1]/max(yMax[1] - yMin[1], C.eps) else 0;
  errorNoDeadband = if time > tStep + samplePeriod then dMax[2]/max(yMax[1] - yMin[1], C.eps) else 0;
  ratioPMECH = if time > tStep + samplePeriod then (yMax[2] - yMin[2])/max(yMax[3] - yMin[3], C.eps) else 0;
  connect(loadStep.y, plant.dP) annotation (Line(points={{-59,0},{-40,0},{-40,40},{-22.8571,40}}, color={0,0,127}));
  connect(loadStep.y, linDeadband.u[1]) annotation (Line(points={{-59,0},{-40,0},{-40,-20},{-22,-20}}, color={0,0,127}));
  connect(loadStep.y, linNoDeadband.u[1]) annotation (Line(points={{-59,0},{-40,0},{-40,-60},{-22,-60}}, color={0,0,127}));
  connect(linDeadband.y, yDeadband.u) annotation (Line(points={{1,-20},{38,-20}}, color={0,0,127}));
  connect(linNoDeadband.y, yNoDeadband.u) annotation (Line(points={{1,-60},{38,-60}}, color={0,0,127}));
  annotation (experiment(StopTime=20, Interval=0.001, Tolerance=1e-06), Documentation(info="<html>
<p>
The deadband study of the application case (see the section on the deadband of the
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a>): the plant
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a> with a deadband
<code>db</code> in its governor, and two linear models, all after the same load step <code>dPstep</code>:
</p>
<ul>
<li><code>linDeadband</code>, with the matrices of
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.PlantDeadbandLinear\">Data.PlantDeadbandLinear</a>: the
linearization of this plant. The operating point is in the middle of the deadband, where its slope is zero, so the model is the
same for every <code>db</code> greater than zero;</li>
<li><code>linNoDeadband</code>, with the matrices of
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Data.PlantPadeDelayLinear\">Data.PlantPadeDelayLinear</a>: the
linearization of the plant with <code>db = 0</code>.</li>
</ul>
<p>
Simulate for 20 s and plot, for SPEED (1), PMECH (2) and PELEC (3), the deviations from the operating point
<code>yNonlinear[i]</code>, <code>yDeadband.y[i]</code> and <code>yNoDeadband.y[i]</code>. The values at the end of the
simulation of these four variables are one column of the table in the Readme:
</p>
<ul>
<li><code>largestSpeed</code>: the disturbance leaves the deadband when it is greater than <code>db</code>;</li>
<li><code>errorDeadband</code> and <code>errorNoDeadband</code>: the largest error of each linear model in SPEED, as a
fraction of the SPEED swing (the table gives <code>100*errorDeadband</code> and <code>100*errorNoDeadband</code>, in percent);</li>
<li><code>ratioPMECH</code>: how much the governor acts, from 0 (inside the deadband) towards 1 (no deadband).</li>
</ul>
<p>
Change <code>dPstep</code> to 0.1, 0.3, 0.5 and 1.0 pu for the other columns. The scripts of the three tools, and
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Analysis.DeadbandStudy\">Analysis.DeadbandStudy</a> in Dymola,
do this and print the table.
</p>
</html>"));
end LinearVsNonlinearDeadband;
