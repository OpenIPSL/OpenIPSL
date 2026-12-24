within OpenIPSL.NonElectrical.Continuous;
block SimpleLagLimVar
  "First order lag transfer function block with a non windup limiter and variable limits"
  extends Modelica.Blocks.Interfaces.SISO(y(start=y_start));
  Modelica.Blocks.Interfaces.RealInput outMax annotation (Placement(
        transformation(extent={{98,106},{138,146}}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=-90,
        origin={80,140})));
  Modelica.Blocks.Interfaces.RealInput outMin annotation (Placement(
        transformation(extent={{-90,-6},{-50,34}}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={-80,-140})));
  Modelica.Blocks.Sources.RealExpression const(y=T)
    annotation (Placement(transformation(extent={{-58,32},{-38,52}})));
  parameter Real K "Gain";
  parameter Types.Time T "Lag time constant" annotation(Evaluate = true);
  parameter Real y_start "Output start value";
  parameter Real T_mod=if T < Modelica.Constants.eps then 1000 else T;
  parameter Types.Time T_aw=1e-4 "Time constant with which the state settles on a limit and follows a moving one (must be positive; at most T is used)"
    annotation (Dialog(tab="Advanced"));
  Real state "State of the lag, which settles on the limits and follows them; the limited signal is y";
protected
  parameter Types.Time T_lim=min(T_aw, T_mod) "Time constant used at the limits: not longer than that of the lag, so that the lag is not slowed between its limits";
initial equation
  state = y_start;
equation
  assert(T_aw > 0, "T_aw, the time constant with which the state settles on a limit, must be positive");
  der(state) = max((outMin - state)/T_lim, min((outMax - state)/T_lim, (K*u - y)/T_mod))
    "The rate of the lag, bounded by the rates at which the state settles on its limits";
  if abs(const.y) <= Modelica.Constants.eps then
    y = max(min(u*K, outMax), outMin);
  else
    y = max(min(state, outMax), outMin);
  end if;
  annotation (
    Documentation(info="<html>
<p>First order lag <code>K/(1 + sT)</code> with a non-windup limiter whose limits <code>outMin</code> and
<code>outMax</code> are inputs, as in IEEE Std. 421.5-2005, Annex E (non-windup limit on a single time constant
block): the output stops at a limit and leaves it as soon as the input turns back. The
excitation systems use it with limits that are proportional to the terminal voltage.</p>
<p>The state moves at the rate <code>(K*u - y)/T</code> of the lag, but never faster towards a limit than
<code>(outMax - state)/T_lim</code> (and the same at <code>outMin</code>). <code>T_lim</code> is the smaller of
<code>T_aw</code> and <code>T</code>, so that a step between the limits is never slowed. The state therefore settles on the
limit instead of running past it. When a limit moves to the inner side of the state, the bound changes sign and takes
the state along with the limit, so that after a dip of the limit the output starts from where the limit held it and rises
with the lag. The bound acts only where the lag would reach the limit within about <code>T_lim</code>; elsewhere the
equation is the lag's own.</p>
<p>The limited signal is the output <code>y</code>, which is never outside the limits; the state can be, while it follows
them. Take a limit that the output has reached and that the lag would carry it past. While the limit moves inwards, the
output is exactly on it and the state lies outside it, once settled, by the speed of the limit times <code>T_lim</code>.
While the limit moves outwards more slowly than the lag would, the output trails it, once settled, by as much.</p>
<p>When the limit drops for a time <code>t</code> only, the state covers all but the fraction <code>exp(-t/T_lim)</code>
of its way to the lowered limit, and the output jumps by that remainder when the limit returns: less than 1 % of the way
after 5 <code>T_lim</code>, which is 0.5 ms with the default <code>T_aw</code> and a lag that is not shorter than it. A dip as
long as a fault leaves no jump.</p>
<p>The rate is a continuous function of the state, the input and the limits: the block needs no event and no reset of its
state. The default <code>T_aw = 1e-4</code> s is short compared with the time constants of the regulators. An explicit
solver with a fixed step needs a step shorter than <code>T_lim</code>; a larger <code>T_aw</code> allows a longer one.</p>
<p>With <code>T = 0</code> there is no lag: the output is the limited gain <code>K*u</code> and the state is not used.</p>
<p>The test <a href=\"modelica://OpenIPSL.Tests.NonElectrical.Continuous.SimpleLagLimVar\">Tests.NonElectrical.Continuous.SimpleLagLimVar</a>
drives the block against fixed and moving limits.</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td>IEEE Std. 421.5-2005, Annex E</td>
</tr>
<tr>
<td><p>Last update</p></td>
<td>2015-11-25</td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p><a href=\"https://github.com/tinrabuzin\">@tinrabuzin</a></p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,
            100}}), graphics={Line(points={{40,100},{60,140},{100,140}}, color=
          {0,0,0}),Text(
          extent={{-20,68},{20,8}},
          textColor={0,0,255},
          textString="K"),Line(
          points={{-80,0},{78,0}},
          color={0,0,255},
          smooth=Smooth.Bezier,
          thickness=0.5),Text(
          extent={{-70,-20},{70,-80}},
          textColor={0,0,255},
          textString="1 + Ts"),Line(points={{-100,-140},{-60,-140},{-40,-100}},
          color={0,0,0})}),
    Diagram);
end SimpleLagLimVar;
