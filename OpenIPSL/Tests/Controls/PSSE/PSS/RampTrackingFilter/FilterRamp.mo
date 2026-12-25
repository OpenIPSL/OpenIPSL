within OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter;
model FilterRamp "Ramp-tracking filter alone on a ramp: with T_1 = M*T_2 it follows the ramp"
  extends Modelica.Icons.Example;
  Modelica.Blocks.Sources.Ramp ramp(
    height=1,
    duration=2,
    startTime=0.5) "Input: a ramp of slope 0.5 per second from 0.5 s to 2.5 s"
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  OpenIPSL.NonElectrical.Continuous.RampTrackingFilter filter(
    T_1=0.5,
    T_2=0.1,
    M=5,
    N=1) "Filter with T_1 = M*T_2"
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  Real e = ramp.y - filter.y "Tracking error";
equation
  assert(time < 2.0 or time > 2.5 or abs(e) < 1e-3, "FilterRamp: the filter does not follow the ramp; its order is not M*N", AssertionLevel.error) "Regression check: from 2.0 s to 2.5 s the ramp is steady and the error must be near zero";
  connect(ramp.y, filter.u) annotation (Line(points={{-39,0},{-2,0}}, color={0,0,127}));
  annotation (experiment(StopTime=4, Interval=0.001, Tolerance=1e-08), Documentation(info="<html>
<p>The filter [(1 + s&middot;T_1) / (1 + s&middot;T_2)<sup>M</sup>]<sup>N</sup> follows a ramp with no steady-state error when T_1 = M&middot;T_2: its error on a ramp of slope a settles to a&middot;N&middot;(M&middot;T_2 &minus; T_1). Here M = 5, N = 1, T_1 = 0.5 s and T_2 = 0.1 s, and the input rises with slope 0.5 per second from 0.5 s to 2.5 s.</p>
<p>With the filter of order M&middot;N the tracking error <code>e</code> is 3.2e-6 at 2.5 s. With the order M + N of OpenIPSL 3.1.0 the filter has one lag of T_2 too many, and the error settles to T_2 times the slope, 0.050. The figure shows the input, the output of both forms, and the error below.</p>
<p>The model stops with an error if <code>|e|</code> exceeds 1e-3 between 2.0 s and 2.5 s, when the transient of the ramp&apos;s start has decayed and the ramp is still rising, so that a filter of the wrong order fails this test.</p>
<p><img src=\"modelica://OpenIPSL/Resources/images/RampTrackingFilter/RampTrackingFilter_ramp.png\" alt=\"RampTrackingFilter on a ramp: order M*N follows it, order M + N lags it\"/></p>
<p><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter\"><code>RampTrackingFilter</code></a> explains what the tests show.</p>
</html>"));
end FilterRamp;
