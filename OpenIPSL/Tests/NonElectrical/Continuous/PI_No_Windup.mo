within OpenIPSL.Tests.NonElectrical.Continuous;
model PI_No_Windup "PI_No_Windup and PID_No_Windup held at their limits, released, and following a limit"
  extends Modelica.Icons.Example;
  Modelica.Blocks.Sources.TimeTable stepInput(table=[0,0; 1,0; 1,2; 2,2; 2,-0.25; 10,-0.25])
    "Input that holds the output on the upper limit from 1 s to 2 s and then takes it to the lower one"
    annotation (Placement(transformation(extent={{-60,30},{-40,50}})));
  Modelica.Blocks.Sources.Exponentials fallingInput(
    outMax=2,
    riseTime=1,
    riseTimeConst=0.1,
    fallTimeConst=5,
    startTime=1) "Input that falls slowly while it still drives the output beyond the upper limit"
    annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  OpenIPSL.NonElectrical.Continuous.PI_No_Windup holdAndRelease(
    K_P=1,
    K_I=1,
    V_RMAX=1,
    V_RMIN=-1,
    y_start_int=0) annotation (Placement(transformation(extent={{0,30},{20,50}})));
  OpenIPSL.NonElectrical.Continuous.PI_No_Windup followLimit(
    K_P=1,
    K_I=1,
    V_RMAX=1,
    V_RMIN=-1,
    y_start_int=0) annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  OpenIPSL.NonElectrical.Continuous.PID_No_Windup followLimitPID(
    K_P=1,
    K_I=1,
    K_D=0.1,
    T_D=0.05,
    V_RMAX=1,
    V_RMIN=-1,
    y_start_int=0) annotation (Placement(transformation(extent={{0,-50},{20,-30}})));
equation
  when terminal() then
    assert(abs(holdAndRelease.integral.y + 0.75) < 1e-3, "holdAndRelease must end at -0.75");
    assert(abs(followLimit.integral.y - 0.5962) < 1e-3, "followLimit must end at 0.5962");
    assert(abs(followLimitPID.integral.y - 0.6044) < 1e-3, "followLimitPID must end at 0.6044");
  end when;
  connect(stepInput.y, holdAndRelease.u)
    annotation (Line(points={{-39,40},{-2,40}}, color={0,0,127}));
  connect(fallingInput.y, followLimit.u)
    annotation (Line(points={{-39,-20},{-20,-20},{-20,0},{-2,0}}, color={0,0,127}));
  connect(fallingInput.y, followLimitPID.u)
    annotation (Line(points={{-39,-20},{-20,-20},{-20,-40},{-2,-40}}, color={0,0,127}));
  annotation (experiment(StopTime=10, Tolerance=1e-06),
    Documentation(info="<html>
<p>The two controllers of the library with a non-windup limit, <code>PI_No_Windup</code> and
<code>PID_No_Windup</code>, with unit proportional and integral gains and the limits &plusmn;1.</p>
<p>What to plot: the output <code>y</code> and the integral state <code>integral.y</code> of each block.</p>
<ul>
<li><code>holdAndRelease</code>: the input steps to 2 at 1 s, which puts the output on its upper limit. The state stays
at 0 until the input becomes -0.25 at 2 s, falls at 0.25 per second from then on, and stops at -0.75 at 5 s, when the
output reaches the lower limit.</li>
<li><code>followLimit</code>: the input rises to 2 and falls from 2 s on with a time constant of 5 s. From about 1.1 s on
the output stays on the upper limit; from about 5.6 s on the state makes up for the falling proportional part, and it
ends at <code>1 - fallingInput.y</code>, 0.5962.</li>
<li><code>followLimitPID</code>: the same with a derivative part; the state ends at 0.6044.</li>
</ul>
<p>These end values are those of an ideal hold, to four digits, and the test checks them at the end of the run. The taper of the blocks (<code>T_aw</code> = 1e-4 s)
keeps the states 2.5e-5 to 4.6e-5 from them. A state more than 1e-3 from them winds up at a limit or is not released
from it; a run that does not finish shows a hold that goes on and off without end.</p>
</html>"));
end PI_No_Windup;
