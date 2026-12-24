within OpenIPSL.NonElectrical.Continuous;
model PI_No_Windup "PI controller with no wind-up"
  extends Modelica.Blocks.Interfaces.SISO;
  parameter Types.PerUnit K_P "Voltage regulator proportional gain";
  parameter Types.PerUnit K_I "Voltage regulator integral gain";
  parameter Types.PerUnit V_RMAX "Maximum regulator output";
  parameter Types.PerUnit V_RMIN "Minimum regulator output";
  parameter Types.PerUnit y_start_int "Initial output value";
  parameter Types.Time T_aw=1e-4 "Time constant of the anti-windup: beyond a limit the outward rate of the integral state falls to zero over T_aw*|K_I*u| (must be positive)"
    annotation (Dialog(tab="Advanced"));
  Modelica.Blocks.Continuous.Integrator integral(
    k=1,
    use_reset=false,
    initType=Modelica.Blocks.Types.Init.InitialOutput,
    y_start=y_start_int)
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  Modelica.Blocks.Math.Gain proportional(k=K_P)
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  Modelica.Blocks.Math.MultiSum add(nu=2) annotation (Placement(transformation(extent={{38,-10},{58,10}})));
  Modelica.Blocks.Nonlinear.Limiter limiter(uMax=V_RMAX, uMin=V_RMIN)
    annotation (Placement(transformation(extent={{68,-10},{88,10}})));
  Modelica.Blocks.Sources.RealExpression integralRate(y=min(max(K_I*u, min(0, K_I*u + (V_RMIN - add.y)/T_aw)),
        max(0, K_I*u + (V_RMAX - add.y)/T_aw)))
    "Rate of the integral state: K_I*u within the limits and towards them; beyond a limit an outward rate falls to zero over T_aw*|K_I*u|"
    annotation (Placement(transformation(extent={{-80,40},{-60,60}})));
equation
  assert(T_aw > 0, "T_aw, the time constant of the anti-windup, must be positive");
  connect(add.y, limiter.u) annotation (Line(points={{59.7,0},{66,0}}, color={0,0,127}));
  connect(integralRate.y, integral.u)
    annotation (Line(points={{-59,50},{-42,50}}, color={0,0,127}));
  connect(proportional.u, u) annotation (Line(points={{-42,0},{-120,0}},
                        color={0,0,127}));
  connect(limiter.y, y)
    annotation (Line(points={{89,0},{110,0}}, color={0,0,127}));
  connect(integral.y, add.u[1]) annotation (Line(points={{-19,50},{30,50},{30,3.5},{38,3.5}}, color={0,0,127}));
  connect(proportional.y, add.u[2]) annotation (Line(points={{-19,0},{26,0},{26,-3.5},{38,-3.5}}, color={0,0,127}));
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
        graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={28,108,
              200}), Text(
          extent={{0,44},{94,0}},
          textColor={0,0,255},
          textString="Ki"),
                          Text(
          extent={{-64,22},{-18,-18}},
          textColor={0,0,255},
          textString="Kp"),
                          Line(
          points={{24,0},{68,0}},
          color={0,0,255},
          smooth=Smooth.Bezier,
          thickness=0.5),Text(
          extent={{20,4},{72,-44}},
          textColor={0,0,255},
          textString="s"),
        Text(
          extent={{-24,18},{22,-18}},
          textColor={0,0,255},
          textString="+"),
          Line(points={{-100,-140},{-60,-140},{-40,-100}}, color={0,0,0}),
                   Line(points={{40,100},{60,140},{100,140}},color={0,0,0})}),
    Documentation(info="<html>
<p>PI controller with a non-windup limit. The output <code>y</code> is the sum <code>x + K_P*u</code> of the integral
state <code>x</code> and the proportional part, limited to <code>V_RMIN &le; y &le; V_RMAX</code>.</p>
<p>The integral state moves at the rate <code>K_I*u</code> while the sum is within the limits, and whenever the input
drives the sum back towards them. Beyond a limit an outward rate falls linearly to zero over a band of width
<code>T_aw*|K_I*u|</code>: the state is held there, and it is released as soon as the rate <code>K_I*u</code> points
back towards the limits at the sum the input then gives. An input that changes sign so far that the sum lands beyond
the other limit gives an outward rate there too: the output moves to that limit and the state stays held. When the
proportional part takes the sum back inside while the input still drives it out, the state follows the limit and the
output stays on it, as long as the rate <code>K_I*u</code> keeps up.</p>
<p>The rate is a continuous function of the state and the input, so the anti-windup has no switch of its own; only the
output limiter has an event at each crossing of a limit. A hold switched by a condition on the output cannot follow a
limit in this way: it goes on and off without end, or the state winds up, depending on the condition and the tool
(OpenIPSL issue #483). The WECC PI blocks
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses.PIwithNoVariableLimiter\">PIwithNoVariableLimiter</a> and
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses.PIwithVariableLimiter\">PIwithVariableLimiter</a>
use the same rate.</p>
<p><a href=\"modelica://OpenIPSL.NonElectrical.Continuous.PID_No_Windup\">PID_No_Windup</a> extends this block: there the
sum includes the derivative part. The test
<a href=\"modelica://OpenIPSL.Tests.NonElectrical.Continuous.PI_No_Windup\">Tests.NonElectrical.Continuous.PI_No_Windup</a>
drives both blocks to their limits.</p>
</html>"));
end PI_No_Windup;
