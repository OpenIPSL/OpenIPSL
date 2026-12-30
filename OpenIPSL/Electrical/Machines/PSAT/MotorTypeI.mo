within OpenIPSL.Electrical.Machines.PSAT;
model MotorTypeI "Induction Machine - Order I"
  extends OpenIPSL.Electrical.Essentials.pfComponent(
    final enabledisplayPF=false,
    final enablefn=false,
    final enableV_b=false,
    final enableangle_0=true,
    final enablev_0=true,
    final enableQ_0=true,
    final enableP_0=true,
    final enableS_b=true);
  parameter Integer Sup=1 "Start-up control (no effect: the start-up of PSAT is not implemented)" annotation (Dialog(group=
          "Machine parameters"), choices(choice=0, choice=1));
  parameter Types.PerUnit Rs=0.01 "Stator resistance"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.PerUnit Xs=0.15 "Stator reactance"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.PerUnit Rr1=0.05 "1st cage rotor resistance"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.PerUnit Xr1=0.15 "1st cage rotor reactance"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.PerUnit Xm=5 "Magnetizing reactance"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.Time Hm=3 "Inertia constant [Ws/VA]"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.PerUnit a=0.5 "1st coefficient of tau_m(w)"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.PerUnit b=0.00 "2nd coefficient of tau_m(w)"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.PerUnit c=0.00 "3rd coefficient of tau_m(w)"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.Time tup=0 "Start-up time (no effect: the start-up of PSAT is not implemented)"
    annotation (Dialog(group="Machine parameters"));
  Types.PerUnit v(start=v_0) "Bus voltage magnitude";
  Types.Angle anglev(start=angle_0) "Bus voltage angle";
  Types.PerUnit s(start=S0);
  Types.PerUnit Tm;
  Types.PerUnit P(start=P_0/S_b);
  Types.PerUnit Q(start=Q_0/S_b);
  Types.PerUnit Re(start=Re0);
  OpenIPSL.Interfaces.PwPin p(
    vr(start=vr0),
    vi(start=vi0),
    ir(start=ir0),
    ii(start=ii0))
    annotation (Placement(transformation(extent={{90,-10},{110,10}})));
protected
  parameter Types.PerUnit vr0=v_0*cos(angle_0);
  parameter Types.PerUnit vi0=v_0*sin(angle_0);
  parameter Types.PerUnit ir0=(P_0/S_b*vr0 + Q_0/S_b*vi0)/(vr0^2 + vi0^2);
  parameter Types.PerUnit ii0=(P_0/S_b*vi0 - Q_0/S_b*vr0)/(vr0^2 + vi0^2);
  parameter Types.PerUnit A=a + b + c;
  parameter Types.PerUnit B=(-b) - 2*c;
  parameter Types.PerUnit C=c;
  parameter Types.PerUnit Xe=Xs + Xr1;
  parameter Types.PerUnit Pmin=0.01*v_0^2/Xe "Smallest power used for the start values, in proportion to the size of the motor";
  parameter Types.PerUnit Pe0=if P_0/S_b < 0 then min(P_0/S_b, -Pmin) else max(P_0/S_b, Pmin);
  parameter Types.PerUnit Re0=v_0^2/Pe0 "Resistance at the start, for a small slip: always on the side of the smaller slip";
  parameter Types.PerUnit S0=Rr1/(Re0 - Rs) "Slip at the start";
initial equation
  der(s) = 0;
equation
  P = p.vr*p.ir + p.vi*p.ii;
  Q = (-p.vr*p.ii) + p.vi*p.ir;
  anglev = atan2(p.vi, p.vr);
  v = sqrt(p.vr^2 + p.vi^2);
  Tm = A + B*s + C*s*s;
  Re = Rs + Rr1/s;
  //s=Rr1/(Re-Rs);
  der(s) = (Tm - P)/(2*Hm);
  p.ii = (-p.vr/Xm) + (p.vi*Re - p.vr*Xe)/(Re*Re + Xe*Xe);
  p.ir = p.vi/Xm + (p.vr*Re + p.vi*Xe)/(Re*Re + Xe*Xe);
  annotation (Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},
            {100,100}}), graphics={Rectangle(
          fillColor={255,255,255},
          extent={{-100,-100},{100,100}}),Ellipse(
          fillColor={255,255,255},
          extent={{-56,-58},{55.9318,54}}),Text(
          extent={{-50,48},{50,-52}},
          textColor={0,0,0},
          textString="M"),Text(
          origin={0,-76.0978},
          extent={{-57.2101,-15.0},{57.2101,15.0}},
          fontName="Arial",
          textString="%name",
          textColor={0,0,0})}), Documentation(info="<html>
<p>
The motor starts in steady state at the power that its load torque (<code>a</code>, <code>b</code>, <code>c</code>) asks for.
<code>P_0</code>, <code>Q_0</code>, <code>v_0</code> and <code>angle_0</code> are only start values for that solution, so they should come from a power
flow with the same torque. An induction motor has two steady states with the same torque, one with a small slip and one with
a large slip and a low voltage. The start value of the slip is that of the resistance <code>v_0^2/P_0</code>, on the side of the small slip.
For a small <code>P_0</code>, or <code>P_0 = 0</code>, the power used is at least <code>Pmin = 0.01*v_0^2/Xe</code>, with
<code>Xe = Xs + Xr1</code>: it follows the size of the motor, since the parameters are on the system base <code>S_b</code>, so the start
stays on the side of the small slip for a small motor too.
</p>
<p>
The start-up of PSAT is not implemented: <code>Sup</code> and <code>tup</code> have no effect, and the motor is always connected and running at
the start.
</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td><p>PSAT Manual 2.1.8</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-30, see Revisions (2026-12-25 by <a href=\"https://github.com/hubertus65\">@hubertus65</a>; before: September 2015)</p></td>
</tr>
<tr>
<td><p>Revisions</p></td>
<td><p>2026-12-25: start values for the resistance <code>Re</code> and the slip <code>s</code> on the side of the small slip. Before, the
motor started at the large slip in Dymola: 0.895 instead of 1.0335 pu voltage in the test
<code>InductiveMotorI_SIMBOpenline_Test</code>.</p>
<p>2026-12-30: the smallest power used for the start values is <code>Pmin = 0.01*v_0^2/Xe</code>, in proportion to the size of the
motor, instead of 0.01 pu of the system base. Before, a motor below about 1 % of the system base still started at the large slip:
1.58 instead of 0.023 for a 100 kVA motor on a system base of 100 MVA.</p></td>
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
end MotorTypeI;
