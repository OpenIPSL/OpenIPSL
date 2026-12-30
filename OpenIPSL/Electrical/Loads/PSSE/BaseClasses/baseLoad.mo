within OpenIPSL.Electrical.Loads.PSSE.BaseClasses;
partial model baseLoad "Base load for PSSE models"
  extends OpenIPSL.Electrical.Essentials.pfComponent(
    final enabledisplayPF=false,
    final enablefn=false,
    final enableV_b=false,
    final enableS_b=true,
    final enableangle_0=true,
    final enablev_0=true,
    final enableQ_0=true,
    final enableP_0=true);
 import Modelica.ComplexMath.j;
  parameter Types.ComplexPower S_p=Complex(P_0,Q_0)
    "Consumption of original constant power load";
  parameter Types.ComplexPower S_i=Complex(0.0,0.0)
    "Consumption of original constant current load";
  parameter Types.ComplexPower S_y=Complex(0.0,0.0)
    "Consumption of original constant shunt admittance load";
  parameter Complex a=Complex(1.0,0.0)
    "Load transfer fraction for constant current load";
  parameter Complex b=Complex(0.0,1.0)
    "Load transfer fraction for constant shunt admittance load";
  parameter Types.PerUnit PQBRAK=0.7 "Constant power characteristic threshold";
  parameter Integer characteristic=1 "Low voltage characteristic of the constant power and constant current parts"
    annotation (choices(choice=1 "1: quadratic, below PQBRAK, constant power part only", choice=2 "2: as in PSS/E"));
  OpenIPSL.Interfaces.PwPin p(
    vr(start=vr0),
    vi(start=vi0),
    ir(start=ir0),
    ii(start=ii0))
    annotation (Placement(transformation(extent={{-10,90},{10,110}})));
  Types.Angle angle(start=angle_0) "Bus voltage angle";
  Types.PerUnit v(start=v_0) "Bus voltage magnitude";
  Types.PerUnit P "Active power consumption";
  Types.PerUnit Q "Reactive power consumption";
protected
  parameter Types.PerUnit p0=(S_i.re*v_0 + S_y.re*v_0^2 + S_p.re)/S_b "Initial active power";
  parameter Types.PerUnit q0=(S_i.im*v_0 + S_y.im*v_0^2 + S_p.im)/S_b "Initial reactive power";
  parameter Types.PerUnit vr0=v_0*cos(angle_0) "Initial real voltage";
  parameter Types.PerUnit vi0=v_0*sin(angle_0) "Initial imaginary voltage";
  parameter Types.PerUnit ir0=(p0*vr0 + q0*vi0)/(vr0^2 + vi0^2) "Initial real current";
  parameter Types.PerUnit ii0=(p0*vi0 - q0*vr0)/(vr0^2 + vi0^2) "Initial imaginary current";
  parameter Complex S_P=Complex((1 - a.re - b.re)*S_p.re, (1 - a.im - b.im)*S_p.im)
      /S_b "[pu]";
  parameter Complex S_I=(S_i + Complex(a.re*S_p.re/v_0, a.im*S_p.im/v_0))/S_b
    "[pu]";
  parameter Complex S_Y=(S_y + Complex(b.re*S_p.re/v_0^2, b.im*S_p.im/v_0^2))/
      S_b "[pu]";
protected
  constant Types.PerUnit vMin=0.01
    "Smallest threshold of the characteristics; with characteristic 1 the constant current part is a constant admittance below it";
  parameter Types.PerUnit vt=max(PQBRAK, vMin)
    "PQBRAK, at least vMin, so that the constant power part stays a finite admittance at zero voltage";
  Real kP(start=1) "Fraction of the constant power part that is drawn at the voltage v";
  Real kI(start=1) "Fraction of the constant current part that is drawn at the voltage v";
  Real kPv "Admittance per unit of the constant power part, kP/v^2, finite at zero voltage";
  Real kIv "Admittance per unit of the constant current part, kI/v, finite at zero voltage";
equation
  P = p.vr*p.ir + p.vi*p.ii;
  Q = (-p.vr*p.ii) + p.vi*p.ir;
  angle = atan2(p.vi, p.vr);
  v = sqrt(p.vr^2 + p.vi^2);
  kP = kPv*v^2;
  kI = kIv*v;
  if characteristic == 1 then
    kPv = smooth(1, noEvent(if v < vt/2 then 2/vt^2 elseif v < vt then (1 - 2*((v - vt)/vt)^2)/v^2 else 1/v^2));
    kIv = noEvent(1/max(v, vMin));
  else
    kPv = smooth(1, noEvent(if v < vt then ((4 + 6*vt) - (3 + 4*vt)*v/vt)/(vt^2*(vt + sqrt(
      vt^2 + (4 + 6*vt)*v/vt - (3 + 4*vt)*(v/vt)^2))) else 1/v^2)) "PSS/E's function CNSTPQ divided by v^2";
    kIv = smooth(1, noEvent(if v < 0.5 then 12*(1 - v)/(1 + sqrt(1 + 12*v*(1 - v))) else 1/v)) "PSS/E's function CNSTCR divided by v";
  end if;
  annotation (Icon(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}}), graphics={Line(points={{-100,100},{100,100},{0,-100},
          {-100,100}}, color={28,108,200}),Text(
          extent={{-60,80},{60,40}},
          textColor={28,108,200},
          textString="%P_0+j%Q_0"),Text(
          extent={{-150,-110},{150,-150}},
          textColor={0,0,255},
          textString="%name")}), Documentation(info="<html>
<p>The PSS&reg;E load: a constant power, a constant current and a constant admittance part. <code>S_p</code>,
<code>S_i</code> and <code>S_y</code> are the three parts at 1 pu voltage; the fractions <code>a</code> and
<code>b</code> of <code>S_p</code> are converted, at the voltage <code>v_0</code>, to constant current and to constant
admittance, the real part for the active and the imaginary part for the reactive power.</p>
<h4>Equations</h4>
<p>Each load sets its current as that of an admittance which follows from the voltage magnitude <code>v</code>,
<code>ir = G*vr + B*vi</code> and <code>ii = G*vi - B*vr</code> with</p>
<p><code>G + jB = S_Y + kI/v * S_I + kP/v^2 * S_P</code></p>
<p>Both quotients stay finite as <code>v</code> goes to zero, so that the current is zero at zero voltage.
Written for the power instead (<code>P = vr*ir + vi*ii</code>), the equations hold at zero voltage for any current, and
a simulation can stay there after a fault at the load bus is cleared.</p>
<h4>Low voltage characteristic</h4>
<p>At low voltage only the fraction <code>kP</code> of the constant power part and <code>kI</code> of the constant
current part is drawn. With <code>vt = max(PQBRAK, 0.01)</code> and <code>u = v/vt</code>:</p>
<ul>
<li><code>characteristic = 2</code>, as in PSS&reg;E:
<br><code>kP = u*(sqrt(vt^2 + (4 + 6*vt)*u - (3 + 4*vt)*u^2) - vt)</code> for <code>v &lt; vt</code>,
<br><code>kI = sqrt(1 + 12*v*(1 - v)) - 1</code> for <code>v &lt; 0.5</code>.
<br>The current of each part is an arc of an ellipse through zero that meets the curve of constant power at
<code>vt</code>, and that of constant current at 0.5 pu, without a kink. The formulas were identified from the values
that the functions <code>CNSTPQ</code> and <code>CNSTCR</code> of PSS&reg;E 36.2.1 return, and reproduce them within 5e-7
for <code>vt</code> from 0.05 to 1.</li>
<li><code>characteristic = 1</code>, the default, is not the one of PSS&reg;E:
<br><code>kP = 2*u^2</code> for <code>v &lt; vt/2</code> and <code>kP = 1 - 2*(u - 1)^2</code> up to <code>vt</code>; the
constant current part is not reduced, and is a constant admittance below 0.01 pu. The two
pieces meet at <code>v = vt/2</code> without a jump; the earlier version gave <code>kP = 1</code> at exactly
<code>v = PQBRAK/2</code>.</li>
</ul>
<p>A <code>PQBRAK</code> below 0.01 pu is taken as 0.01 pu, so that the current of the constant power part stays finite
at zero voltage, also when the load is switched off or has no constant power part.</p>
<p>Use <code>characteristic = 2</code> to compare with PSS&reg;E. The default is 1 so that existing models keep their
results.</p>
<h4>References</h4>
<p>PSS&reg;E Program Operation Manual, section \"Load\" of the power flow boundary conditions; PSS&reg;E API Manual,
functions <code>cnstpq</code> and <code>cnstcr</code>.</p>
</html>"));
end baseLoad;
