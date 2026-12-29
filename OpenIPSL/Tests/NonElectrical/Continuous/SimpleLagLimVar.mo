within OpenIPSL.Tests.NonElectrical.Continuous;
model SimpleLagLimVar "SimpleLagLimVar leaving a fixed limit, after a dip of its upper limit, between moving limits, with a lag shorter than T_aw, and without a lag"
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
  Modelica.Blocks.Sources.Step stepInput(height=0.8, startTime=2) "Step that stays between the limits"
    annotation (Placement(transformation(extent={{-70,-150},{-50,-130}})));
  Modelica.Blocks.Sources.Constant stepMax(k=1) "Fixed upper limit"
    annotation (Placement(transformation(extent={{56,-121},{44,-109}})));
  Modelica.Blocks.Sources.Constant stepMin(k=-1) "Fixed lower limit"
    annotation (Placement(transformation(extent={{-36,-171},{-24,-159}})));
  OpenIPSL.NonElectrical.Continuous.SimpleLagLimVar shortLag(
    K=1,
    T=0.02,
    T_aw=0.2,
    y_start=0) annotation (Placement(transformation(extent={{0,-150},{20,-130}})));
  Modelica.Blocks.Sources.Constant noLagInput(k=0.8) "Input within the undisturbed limits"
    annotation (Placement(transformation(extent={{-70,-220},{-50,-200}})));
  Modelica.Blocks.Sources.TimeTable noLagMax(table=[0,1; 2,1; 2,0.4; 4,0.4; 4,1; 10,1]) "Upper limit that dips below the input from 2 s to 4 s"
    annotation (Placement(transformation(extent={{56,-191},{44,-179}})));
  Modelica.Blocks.Sources.Constant noLagMin(k=-1) "Fixed lower limit"
    annotation (Placement(transformation(extent={{-36,-241},{-24,-229}})));
  OpenIPSL.NonElectrical.Continuous.SimpleLagLimVar noLag(
    K=1,
    T=0,
    y_start=0.8) annotation (Placement(transformation(extent={{0,-220},{20,-200}})));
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
  connect(stepInput.y, shortLag.u)
    annotation (Line(points={{-49,-140},{-2,-140}}, color={0,0,127}));
  connect(stepMax.y, shortLag.outMax)
    annotation (Line(points={{43.4,-115},{18,-115},{18,-126}}, color={0,0,127}));
  connect(stepMin.y, shortLag.outMin)
    annotation (Line(points={{-23.4,-165},{2,-165},{2,-154}}, color={0,0,127}));
  connect(noLagInput.y, noLag.u)
    annotation (Line(points={{-49,-210},{-2,-210}}, color={0,0,127}));
  connect(noLagMax.y, noLag.outMax)
    annotation (Line(points={{43.4,-185},{18,-185},{18,-196}}, color={0,0,127}));
  connect(noLagMin.y, noLag.outMin)
    annotation (Line(points={{-23.4,-235},{2,-235},{2,-224}}, color={0,0,127}));
  annotation (Diagram(coordinateSystem(extent={{-100,-260},{100,120}})),
    experiment(StopTime=10, Tolerance=1e-06),
    Documentation(info="<html>
<p>The lag with variable limits, <code>SimpleLagLimVar</code>, with unit gain, driven against its limits in three ways, once between them, and once without a lag.</p>
<p>What to plot: the output <code>y</code>, the state <code>state</code> and the limits of each block.</p>
<ul>
<li><code>leaveLimit</code>: fixed limits &plusmn;1 and an input that rises to 2 and falls slowly from 2 s on. The output
leaves the upper limit when the input falls below it, at 3.39 s, and follows the input from then on; it ends at
0.0407.</li>
<li><code>limitDip</code>: a constant input of 0.8 and an upper limit that dips from 1 to 0.4 between 2 s and 4 s. The
output is 0.4 during the dip and returns to 0.8 with the time constant of the lag; it is 0.653 at 4.2 s and never exceeds
the input.</li>
<li><code>movingLimits</code>: a sine input of amplitude 2 and two limits that move as sines of other frequencies. The
output approaches a limit with the time constant of the lag. While the lag would carry it further, it is exactly on a
limit that moves inwards, and trails one that moves outwards, once settled, by the speed of the limit times
<code>T_aw</code>, which is 2.5e-4 where the upper limit moves fastest. Then it follows the input back; it ends at
-0.3019.</li>
<li><code>shortLag</code>: a step to 0.8 at 2 s between fixed limits &plusmn;1, with a lag of 0.02 s and a longer
<code>T_aw</code> of 0.2 s. The limits do not slow the lag: the output is 0.506 at 2.02 s and ends at 0.8.</li>
<li><code>noLag</code>: the input and the limits of <code>limitDip</code> with <code>T = 0</code>. The output is 0.4
during the dip and 0.8 before and after it, without a transient. The state is not used and stays at its start value of
0.8.</li>
</ul>
<p>Other values show a state that runs past its limit and keeps the output there after the input has turned back, or an
output that jumps back with the limit after a dip although the block has a lag (<code>limitDip</code>).</p>
</html>"));
end SimpleLagLimVar;
