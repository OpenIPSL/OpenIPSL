within OpenIPSL.Electrical.Controls.PSSE.TG.BaseClasses.GGOV1;
model AccelerationLimiter
  "GE General GGOV1 and GGOV1DU Governor Acceleration Control"
  parameter Types.PerUnit Ka=10 "Acceleration limiter gain";
  parameter Types.Time Ta=0.1 "Acceleration limiter time constant";
  parameter Types.Time DELT=0.001 "Time step used in simulation (greater than 0)";
  parameter Types.PerUnit fsr0 "Initial value of the low value select output";
  Modelica.Blocks.Math.Gain acceleration(k=Ka*DELT) annotation (Placement(transformation(extent={{4,-4},{24,16}})));
  Modelica.Blocks.Math.Add add annotation (Placement(transformation(extent={{46,-18},{66,2}})));
  Modelica.Blocks.Interfaces.RealInput SPEED
    "Machine speed deviation from nominal (pu)"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}), iconTransformation(extent={{-140,-60},{-100,-20}})));
  Modelica.Blocks.Continuous.Derivative s8(
    k=1,
    T=Ta,
    y_start=0,
    initType=Modelica.Blocks.Types.Init.InitialOutput) annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Modelica.Blocks.Math.Add add1(k2=-1) annotation (Placement(transformation(extent={{-30,-4},{-10,16}})));
  Modelica.Blocks.Continuous.FirstOrder fsrLag(
    k=1,
    T=DELT,
    initType=Modelica.Blocks.Types.Init.InitialOutput,
    y_start=fsr0) "Low value select output of the time step before" annotation (Placement(transformation(extent={{-20,-90},{0,-70}})));
  Modelica.Blocks.Sources.BooleanExpression limiterOff(y=abs(Ka*ASET) <= 0) "True if Ka = 0 or ASET = 0"
    annotation (Placement(transformation(extent={{0,24},{60,44}})));
  Modelica.Blocks.Sources.Constant noLimit(k=C.inf) annotation (Placement(transformation(extent={{40,60},{60,80}})));
  Modelica.Blocks.Logical.Switch onOff "The limiter, or no limit" annotation (Placement(transformation(extent={{76,-10},{96,10}})));
protected
  parameter Types.PerUnit s80(fixed=false);
public
  Modelica.Blocks.Interfaces.RealInput ASET
    "Acceleration limiter setpoint (p.u./s)"
    annotation (Placement(transformation(extent={{-140,60},{-100,100}}),
                                                                       iconTransformation(extent={{-140,20},{-100,60}})));
  Modelica.Blocks.Interfaces.RealOutput FSRA
    "Acceleration Controller Output"
    annotation (Placement(transformation(extent={{100,-10},{120,10}}),iconTransformation(extent={{100,30},{120,50}})));
  Modelica.Blocks.Interfaces.RealInput FSR "Low value select output, before the valve position limits" annotation (Placement(transformation(extent={{-140,-100},{-100,-60}}),
                                                                                                              iconTransformation(extent={{140,-60},{100,-20}})));
initial equation
  s80 = 0;

equation
  assert(DELT > 0, "GGOV1: the time step DELT of the acceleration limiter must be greater than 0");
  connect(acceleration.y, add.u1) annotation (Line(
      points={{25,6},{34,6},{34,-2},{44,-2}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(s8.y, add1.u2) annotation (Line(
      points={{-59,0},{-32,0}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(acceleration.u, add1.y) annotation (Line(
      points={{2,6},{-9,6}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(add1.u1, ASET) annotation (Line(points={{-32,12},{-44,12},{-44,80},{-120,80}},
                                                                                       color={0,0,127}));
  connect(s8.u, SPEED) annotation (Line(points={{-82,0},{-120,0}}, color={0,0,127}));
  connect(FSR, fsrLag.u) annotation (Line(points={{-120,-80},{-22,-80}}, color={0,0,127}));
  connect(fsrLag.y, add.u2) annotation (Line(points={{1,-80},{34,-80},{34,-14},{44,-14}}, color={0,0,127}));
  connect(add.y, onOff.u3) annotation (Line(points={{67,-8},{74,-8}}, color={0,0,127}));
  connect(limiterOff.y, onOff.u2) annotation (Line(points={{63,34},{66,34},{66,10},{70,10},{70,0},{74,0}}, color={255,0,255}));
  connect(noLimit.y, onOff.u1) annotation (Line(points={{61,70},{72,70},{72,8},{74,8}}, color={0,0,127}));
  connect(onOff.y, FSRA) annotation (Line(points={{97,0},{110,0}}, color={0,0,127}));
  annotation (
    Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,255}),Text(
          extent={{-90,50},{-60,30}},
          textColor={28,108,200},
          textString="ASET"), Text(
                    extent={{-70,52},{70,-50}},
                    textColor={28,108,200},
                    textString="Acceleration
Limiter"),Text( extent={{-90,-30},{-50,-50}},
                    textColor={28,108,200},
                    textString="SPEED"),Text(
                    extent={{60,52},{90,30}},
                    textColor={28,108,200},
                    textString="FSRA"),Text(
                    extent={{60,-30},{90,-50}},
                    textColor={28,108,200},
                    textString="FSR")}),
    Documentation(info="<html>
<p>The following documentation is adapted from
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[PSSE-Models], chapter 7.12</a>:</p>
<blockquote>
<p>This is an acceleration control system for the general purpose Turbine/Governor models GGOV1 and GGOV1DU.
</p>
</blockquote>
<p>
The limiter restricts how fast the fuel stroke can rise while the machine accelerates. In one time step it allows the
low value select output to rise by at most <code>Ka DELT (ASET - a)</code>, where <code>a</code> is the acceleration of the machine,
the derivative of <code>SPEED</code> filtered with the time constant <code>Ta</code>:
</p>
<blockquote>
<p>
<code>FSRA(t)</code> = <code>FSR(t - DELT)</code> + <code>Ka DELT (ASET - a(t))</code>
</p>
</blockquote>
<p>
<code>FSR</code> is the output of the low value select before the limits <code>Vmin</code> and <code>Vmax</code>, and its value of the
time step before is the output of the first-order lag <code>fsrLag</code> with the time constant <code>DELT</code>. While the limiter is
the signal selected, <code>FSR = FSRA</code>, and the output of the lag moves at the rate
</p>
<blockquote>
<p>
d<code>fsrLag.y</code>/dt = <code>Ka (ASET - a)</code>,
</p>
</blockquote>
<p>
whatever the value of <code>DELT</code>: down when the acceleration is above <code>ASET</code>, up when it is below. The fuel stroke
<code>FSR</code> moves with it, ahead by <code>Ka DELT (ASET - a)</code> only. The lag is needed: with
<code>FSR</code> of the same instant the equation of the selected limiter would be <code>FSR = FSR + Ka DELT (ASET - a)</code>, which has no
solution when <code>a</code> differs from <code>ASET</code>.
</p>
<p>
The equation in <code>t - DELT</code> is the one of PSS&reg;E 36.2.1, whose own runs fulfil it at every time step within 3e-8 pu,
with steps of 0.5, 1 and 2 ms. PSS&reg;E has no acceleration limiter when <code>Ka</code> or <code>ASET</code> is 0; here <code>FSRA</code> is then
infinite.
</p>
<p>
A smaller <code>DELT</code> gives a closer result: when the fuel stroke starts to rise or to fall, the output of the lag is late by about
<code>DELT</code>. On the test
<a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1AccelerationLimit\">GGOV1AccelerationLimit</a> the mechanical power,
0.40 pu at the start, is compared with PSS&reg;E 36.2.1 at a step of 0.2 ms, the largest difference over 10 seconds in pu:
</p>
<table cellspacing=\"1\" cellpadding=\"2\" border=\"1\">
<tr><th></th><th>0.1 ms</th><th>1 ms</th><th>2 ms</th><th>5 ms</th></tr>
<tr><td>This model with <code>DELT</code> of</td><td>2.8e-5</td><td>4.1e-4</td><td>-</td><td>2.1e-3</td></tr>
<tr><td>PSS&reg;E at a step of</td><td>-</td><td>6.1e-5</td><td>1.4e-4</td><td>3.8e-4</td></tr>
</table>
<p>
With the default of 1 ms the model is about as close to this run as PSS&reg;E itself is at a step of 5 ms.
</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\"><tr>
<td><p>Reference</p></td>
<td><p>PSS&reg;E Models</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-13</p></td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p><a href=\"https://github.com/maguilerac\">@maguilerac</a>,
       <a href=\"https://github.com/marcelofcastro\">@marcelofcastro</a></p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"));
end AccelerationLimiter;
