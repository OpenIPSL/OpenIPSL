within OpenIPSL.Electrical.Loads.PSAT;
model ExponentialRecovery "Exload - Exponential Recovery Load"
  extends BaseClasses.baseLoad;
  parameter Types.Time Tp=1 "Active power time constant";
  parameter Types.Time Tq=1 "Reactive power time constant";
  parameter Real alpha_s=2 "Static active power exponent";
  parameter Real alpha_t=1.5 "Dynamic active power exponent";
  parameter Real beta_s=2 "Static reactive power exponent";
  parameter Real beta_t=1.5 "Dynamic reactive power exponent";
  Types.PerUnit ps "Static real power absorption";
  Types.PerUnit pt "Transient real power absorption";
  Types.PerUnit qs "Static imaginary power absorption";
  Types.PerUnit qt "Transient imaginary power absorption";
protected
  Real xp(start=0);
  Real xq(start=0);
initial equation
  xp = 0 "As in PSAT: P starts at pt, which is P_0 when the bus starts at v_0";
  xq = 0 "As in PSAT: Q starts at qt, which is Q_0 when the bus starts at v_0";
equation
  der(xp) = (-xp/Tp) + ps - pt;
  P = xp/Tp + pt;
  ps = P_0/S_b*(v/v_0)^alpha_s;
  pt = P_0/S_b*(v/v_0)^alpha_t;
  der(xq) = (-xq/Tq) + qs - qt;
  Q = xq/Tq + qt;
  qs = Q_0/S_b*(v/v_0)^beta_s;
  qt = Q_0/S_b*(v/v_0)^beta_t;
  annotation (
    Documentation(info="<html>
<p>The recovery states start at zero, as in PSAT: the initial equations <code>xp = 0</code> and
<code>xq = 0</code> give <code>P = pt</code> and <code>Q = qt</code> at t = 0. When the bus starts at
<code>v_0</code>, the power flow voltage, the load starts at rest with <code>P_0</code> and <code>Q_0</code>;
otherwise it starts with its transient characteristic and recovers with the time constants
<code>Tp</code> and <code>Tq</code>. Without the equations each tool chose which states to start at their
start values.</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td><p>PSAT Manual 2.1.8</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td>2026-12-28 (first version 2015-09)</td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p>Joan Russinol, KTH Royal Institute of Technology</p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"));
end ExponentialRecovery;
