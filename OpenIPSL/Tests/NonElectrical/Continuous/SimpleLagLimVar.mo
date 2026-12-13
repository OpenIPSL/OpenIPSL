within OpenIPSL.Tests.NonElectrical.Continuous;
model SimpleLagLimVar "SimpleLagLimVar leaving a fixed limit, after a dip of its upper limit, and between moving limits"
  extends Modelica.Icons.Example;
  Modelica.Blocks.Sources.Exponentials fallingInput(
    outMax=2,
    riseTime=1,
    riseTimeConst=0.01,
    fallTimeConst=2,
    startTime=1) "Input that rises to 2 at 1 s and falls slowly back through the upper limit from 2 s on"
    annotation (Placement(transformation(extent={{-70,60},{-50,80}})));
  Modelica.Blocks.Sources.Constant fixedMax(k=1) "Fixed upper limit"
    annotation (Placement(transformation(extent={{56,89},{44,101}})));
  Modelica.Blocks.Sources.Constant fixedMin(k=-1) "Fixed lower limit"
    annotation (Placement(transformation(extent={{-36,39},{-24,51}})));
  OpenIPSL.NonElectrical.Continuous.SimpleLagLimVar leaveLimit(
    K=1,
    T=0.2,
    y_start=0) annotation (Placement(transformation(extent={{0,60},{20,80}})));
  Modelica.Blocks.Sources.Constant constantInput(k=0.8) "Input within the undisturbed limits"
    annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  Modelica.Blocks.Sources.TimeTable dippedMax(table=[0,1; 2,1; 2,0.4; 4,0.4; 4,1; 10,1]) "Upper limit that dips below the input from 2 s to 4 s"
    annotation (Placement(transformation(extent={{56,19},{44,31}})));
  Modelica.Blocks.Sources.Constant dippedMin(k=-1) "Fixed lower limit"
    annotation (Placement(transformation(extent={{-36,-31},{-24,-19}})));
  OpenIPSL.NonElectrical.Continuous.SimpleLagLimVar limitDip(
    K=1,
    T=0.2,
    y_start=0.8) annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  Modelica.Blocks.Sources.Sine sineInput(amplitude=2, f=0.5) "Input that exceeds both limits"
    annotation (Placement(transformation(extent={{-70,-80},{-50,-60}})));
  Modelica.Blocks.Sources.Sine movingMax(
    amplitude=0.5,
    f=0.8,
    offset=1) "Moving upper limit"
    annotation (Placement(transformation(extent={{56,-51},{44,-39}})));
  Modelica.Blocks.Sources.Sine movingMin(
    amplitude=0.4,
    f=0.3,
    offset=-1) "Moving lower limit"
    annotation (Placement(transformation(extent={{-36,-101},{-24,-89}})));
  OpenIPSL.NonElectrical.Continuous.SimpleLagLimVar movingLimits(
    K=1,
    T=0.05,
    y_start=0) annotation (Placement(transformation(extent={{0,-80},{20,-60}})));
equation
  connect(fallingInput.y, leaveLimit.u)
    annotation (Line(points={{-49,70},{-2,70}}, color={0,0,127}));
  connect(fixedMax.y, leaveLimit.outMax)
    annotation (Line(points={{43.4,95},{18,95},{18,84}}, color={0,0,127}));
  connect(fixedMin.y, leaveLimit.outMin)
    annotation (Line(points={{-23.4,45},{2,45},{2,56}}, color={0,0,127}));
  connect(constantInput.y, limitDip.u)
    annotation (Line(points={{-49,0},{-2,0}}, color={0,0,127}));
  connect(dippedMax.y, limitDip.outMax)
    annotation (Line(points={{43.4,25},{18,25},{18,14}}, color={0,0,127}));
  connect(dippedMin.y, limitDip.outMin)
    annotation (Line(points={{-23.4,-25},{2,-25},{2,-14}}, color={0,0,127}));
  connect(sineInput.y, movingLimits.u)
    annotation (Line(points={{-49,-70},{-2,-70}}, color={0,0,127}));
  connect(movingMax.y, movingLimits.outMax)
    annotation (Line(points={{43.4,-45},{18,-45},{18,-56}}, color={0,0,127}));
  connect(movingMin.y, movingLimits.outMin)
    annotation (Line(points={{-23.4,-95},{2,-95},{2,-84}}, color={0,0,127}));
  annotation (Diagram(coordinateSystem(extent={{-100,-120},{100,120}})),
    experiment(StopTime=10, Tolerance=1e-06),
    Documentation(info="<html>
<p>The lag with variable limits, <code>SimpleLagLimVar</code>, with unit gain, driven against its limits in three ways.</p>
<p>What to plot: the output <code>y</code>, the state <code>state</code> and the limits of each block.</p>
<ul>
<li><code>leaveLimit</code>: fixed limits &plusmn;1 and an input that rises to 2 and falls slowly from 2 s on. The output
leaves the upper limit when the input falls below it, at 3.39 s, and follows the input from then on; it ends at
0.0407.</li>
<li><code>limitDip</code>: a constant input of 0.8 and an upper limit that dips from 1 to 0.4 between 2 s and 4 s. The
output is 0.4 during the dip and returns to 0.8 with the time constant of the lag; it is 0.653 at 4.2 s and never exceeds
the input.</li>
<li><code>movingLimits</code>: a sine input of amplitude 2 and two limits that move as sines of other frequencies. The
output stays on the limits while the input is beyond them; it ends at -0.3019.</li>
</ul>
<p>Other values show a state that runs past its limit and keeps the output there after the input has turned back, or an
output that jumps back with the limit after a dip.</p>
</html>"));
end SimpleLagLimVar;
