within OpenIPSL.Electrical.Controls.PSSE.TG;
model GGOV1 "GGOV1 - Variation of GE General Governor/Turbine Model [IEEE2013]"
  extends Icons.VerifiedModel;
  parameter Integer Rselect=1 "Feedback signal for governor droop"
    annotation (Evaluate=true, choices(
      choice=1 "Electrical power",
      choice=0 "None (isochronous governor)",
      choice=-1 "Fuel valve stroke (true stroke)",
      choice=-2 "Governor output (requested stroke)"));
  parameter Integer Flag=1 "Switch for fuel source characteristic"
     annotation (Evaluate=true, choices(
       choice=0 "Fuel flow independent of speed",
       choice=1 "Fuel flow proportional to speed"));
  parameter Types.DelayType delay=Types.DelayType.FixedDelay
    "Delay type inside the turbine model (with Teng > 0 use Pade Delay for linearisation)";
  parameter Types.PerUnit R=0.04 "Permanent droop";
  parameter Types.Time T_pelec=1 "Electrical power transducer time constant";
  parameter Types.PerUnit maxerr=0.05 "Maximum value for speed error signal";
  parameter Types.PerUnit minerr=-0.05 "Minimum value for speed error signal";
  parameter Types.PerUnit Kpgov=10 "Governor proportional gain";
  parameter Types.TimeAging Kigov=2 "Governor integral gain";
  parameter Types.Time Kdgov=0 "Governor derivative gain";
  parameter Types.Time Tdgov=1 "Governor derivative controller time constant";
  parameter Types.PerUnit Vmax=1 "Maximum valve position limit";
  parameter Types.PerUnit Vmin=0.15 "Minimum valve position limit";
  parameter Types.Time Tact=0.5 "Actuator time constant";
  parameter Types.PerUnit Kturb=1.5 "Turbine gain";
  parameter Types.PerUnit Wfnl=0.2 "No load fuel flow";
  parameter Types.Time Tb=0.1 "Turbine lag time constant";
  parameter Types.Time Tc=0 "Turbine lead time constant";
  parameter Types.Time Teng=0 "Transport lag time constant (0 for gas and steam turbines: no transport lag; for a reciprocating diesel engine 15/N + 60/(n*N), N in rpm, n cylinders firing per revolution)";
  parameter Types.Time Tfload=3 "Load Limiter time constant";
  parameter Types.PerUnit Kpload=2 "Load limiter proportional gain for PI controller";
  parameter Types.TimeAging Kiload=0.67 "Load limiter integral gain for PI controller";
  parameter Types.PerUnit Ldref=1 "Load limiter reference value";
  parameter Types.PerUnit Dm=0 "Mechanical damping coefficient";
  parameter Types.TimeAging Ropen=0.1 "Maximum valve opening rate";
  parameter Types.TimeAging Rclose=-0.1 "Maximum valve closing rate";
  parameter Types.TimeAging Kimw=0 "Power controller (reset) gain";
  parameter Types.TimeAging Aset=0.1 "Acceleration limiter setpoint (0: no acceleration limiter)";
  parameter Types.PerUnit Ka=10 "Acceleration limiter gain (0: no acceleration limiter)";
  parameter Types.Time Ta=0.1 "Acceleration limiter time constant";
  parameter Types.ActivePower Trate=0 "Turbine rating, the base of the per unit parameters (0: they are on the machine base)";
  parameter Types.ApparentPower M_b=0 "Machine base power, the M_b of the machine (required with Trate > 0)";
  parameter Types.PerUnit db=0 "Speed governor deadband";
  parameter Types.Time Tsa=4 "Temperature detection lead time constant";
  parameter Types.Time Tsb=5 "Temperature detection lag time constant";
  parameter Types.TimeAging Rup=99 "Maximum rate of load limit increase";
  parameter Types.TimeAging Rdown=-99 "Maximum rate of load limit decrease";
  parameter Types.Time DELT=0.001 "Time step used in simulation (greater than 0; only the acceleration limiter uses it)";
  Modelica.Blocks.Interfaces.RealInput SPEED
    "Machine speed deviation from nominal (pu)"
    annotation (Placement(transformation(origin = {-120, 60}, extent = {{-20, -20}, {20, 20}}), iconTransformation(extent = {{-100, 40}, {-60, 80}})));
  Modelica.Blocks.Interfaces.RealInput PELEC
    "Machine electrical power (pu on the machine base)"
    annotation (Placement(transformation(origin = {-120, -60}, extent = {{-20, -20}, {20, 20}}), iconTransformation(extent = {{-100, -80}, {-60, -40}})));
  Modelica.Blocks.Sources.Constant AccelerationSet(k=Aset) annotation (Placement(transformation(origin = {-64, 14}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Sources.Constant P_ref(k=Pref) annotation (Placement(transformation(origin = {-82, -26}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Sources.Constant Pmw_set(k=Pmwset)
    "Supervisory Load Controller Setpoint," annotation (Placement(transformation(origin={-60,-46}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Sources.Constant set(k=Ldref) "load reference" annotation (Placement(transformation(origin = {-62, 80}, extent = {{-10, -10}, {10, 10}})));
  OpenIPSL.Electrical.Controls.PSSE.TG.BaseClasses.GGOV1.Min_select min_select(frs0=fsr0, nu= 3) annotation (Placement(transformation(extent = {{4, -10}, {24, 10}})));
  Modelica.Blocks.Interfaces.RealOutput PMECH "Turbine mechanical power (pu on the machine base)" annotation (
    Placement(transformation(origin = {130, 0}, extent = {{-10, -10}, {10, 10}}), iconTransformation(extent = {{100, -10}, {120, 10}})));
  Modelica.Blocks.Math.Gain toTrate(k=turbineBase) "Electrical power in per unit of the turbine rating"
    annotation (Placement(transformation(origin = {-92, -60}, extent = {{-6, -6}, {6, 6}})));
  Modelica.Blocks.Math.Gain toM_b(k=1/turbineBase) "Mechanical power in per unit of the machine base"
    annotation (Placement(transformation(origin = {106, 0}, extent = {{-6, -6}, {6, 6}})));
  OpenIPSL.Electrical.Controls.PSSE.TG.BaseClasses.GGOV1.LoadLimiter gGOV1_Temp(
    Kturb=Kturb,
    Kpload=Kpload,
    Kiload=Kiload,
    Vmax=Vmax,
    Vmin=Vmin,
    Wfnl=Wfnl) annotation (Placement(transformation(origin = {-30, 80}, extent = {{-10, -10}, {10, 10}})));
  Modelica.Blocks.Nonlinear.Limiter V(uMax=Vmax, uMin=Vmin) annotation (Placement(transformation(origin = {44, 0}, extent = {{-10, -10}, {10, 10}})));
  OpenIPSL.Electrical.Controls.PSSE.TG.BaseClasses.GGOV1.Turbine gGOV1_Turb(
    delay=delay,
    Tact=Tact,
    Kturb=Kturb,
    Tb=Tb,
    Tc=Tc,
    Teng=Teng,
    Tfload=Tfload,
    Dm=Dm,
    Ropen=Ropen,
    Rclose=Rclose,
    Vmax= Vmax,
    Vmin=Vmin,
    Tsa=Tsa,
    Tsb=Tsb,
    DELT=DELT,
    Flag=Flag,
    Wfnl=Wfnl) annotation (Placement(transformation(origin = {82, 0}, extent = {{-10, -10}, {10, 10}})));
  OpenIPSL.Electrical.Controls.PSSE.TG.BaseClasses.GGOV1.AccelerationLimiter gGOV1_Accel(
    Ka=Ka,
    Ta=Ta,
    DELT=DELT,
    fsr0=fsr0) annotation (Placement(transformation(origin = {-30, 0}, extent = {{-10, -10}, {10, 10}})));
  OpenIPSL.Electrical.Controls.PSSE.TG.BaseClasses.GGOV1.PIDGovernor gGOV1_Power(
    Rselect=Rselect,
    R=R,
    T_pelec=T_pelec,
    maxerr=maxerr,
    minerr=minerr,
    Kpgov=Kpgov,
    Kigov=Kigov,
    Kdgov=Kdgov,
    Tdgov=Tdgov,
    Vmax=Vmax,
    Vmin=Vmin,
    Kimw=Kimw,
    db=db,
    Kturb=Kturb,
    Wfnl=Wfnl) annotation (Placement(transformation(origin = {-30, -52}, extent = {{-10, -10}, {10, 10}})));
protected
  parameter Real turbineBase=if Trate > 0 and M_b > 0 then M_b/Trate else 1
    "Change from per unit on the machine base to per unit on the turbine rating";
  parameter Types.PerUnit Pe0(fixed=false);
  parameter Types.PerUnit Pmech0(fixed=false);
  parameter Types.PerUnit Pref(fixed=false);
  parameter Types.PerUnit Pmwset(fixed=false);
  parameter Types.PerUnit fsr0(fixed=false);

initial equation
  Pe0 = toTrate.y;
  Pmech0 = Pe0;
  Pref = R*(if Rselect == 1 then Pe0 elseif Rselect == (-1) or Rselect == (-2) then fsr0 else 0)
    "Droop times the initial value of the feedback signal, so that the speed error starts at zero when no limit is active";
  Pmwset = Pe0;
  fsr0 = Pmech0/Kturb + Wfnl;

equation
  assert(Trate <= 0 or M_b > 0, "GGOV1: a turbine rating Trate > 0 needs M_b, the base of the machine that the governor drives, for example M_b=gENROU.M_b");
  connect(gGOV1_Turb.PMECH, toM_b.u) annotation (
    Line(points = {{93, 0}, {98.8, 0}}, color = {0, 0, 127}));
  connect(toM_b.y, PMECH) annotation (
    Line(points = {{112.6, 0}, {130, 0}}, color = {0, 0, 127}));
  connect(set.y, gGOV1_Temp.LDREF) annotation (
    Line(points = {{-51, 80}, {-42, 80}}, color = {0, 0, 127}));
  connect(min_select.yMin, V.u) annotation (
    Line(points = {{25, 0}, {32, 0}}, color = {0, 0, 127}));
  connect(V.y, gGOV1_Turb.FSR) annotation (
    Line(points = {{55, 0}, {70, 0}}, color = {0, 0, 127}));
  connect(AccelerationSet.y, gGOV1_Accel.ASET) annotation (
    Line(points = {{-53, 14}, {-48, 14}, {-48, 4}, {-42, 4}}, color = {0, 0, 127}));
  connect(gGOV1_Temp.TEXM, gGOV1_Turb.TEXM) annotation (
    Line(points = {{-18, 84}, {82, 84}, {82, 11}}, color = {0, 0, 127}));
  connect(SPEED, gGOV1_Turb.SPEED) annotation (
    Line(points = {{-120, 60}, {64, 60}, {64, 8}, {70, 8}}, color = {0, 0, 127}));
  connect(SPEED, gGOV1_Accel.SPEED) annotation (
    Line(points = {{-120, 60}, {-80, 60}, {-80, -4}, {-42, -4}}, color = {0, 0, 127}));
  connect(PELEC, toTrate.u) annotation (
    Line(points = {{-120, -60}, {-99.2, -60}}, color = {0, 0, 127}));
  connect(toTrate.y, gGOV1_Power.PELEC) annotation (
    Line(points = {{-85.4, -60}, {-42, -60}}, color = {0, 0, 127}));
  connect(Pmw_set.y, gGOV1_Power.PMW_SET) annotation (
    Line(points={{-49,-46},{-46,-46},{-46,-52},{-42,-52}}, color = {0, 0, 127}));
  connect(P_ref.y, gGOV1_Power.P_REF) annotation (
    Line(points = {{-71, -26}, {-46, -26}, {-46, -44}, {-42, -44}}, color = {0, 0, 127}));
  connect(gGOV1_Power.SPEED, SPEED) annotation (
    Line(points = {{-30, -40}, {-30, -12}, {-80, -12}, {-80, 60}, {-120, 60}}, color = {0, 0, 127}));
  connect(toTrate.y, gGOV1_Turb.PELEC) annotation (
    Line(points = {{-85.4, -60}, {-80, -60}, {-80, -90}, {64, -90}, {64, -8}, {70, -8}}, color = {0, 0, 127}));
  connect(gGOV1_Turb.VSTROKE, gGOV1_Power.VSTROKE) annotation (
    Line(points={{93.2,-8},{96,-8},{96,-78},{-34,-78},{-34,-64},{-34,-64}}, color = {0, 0, 127}));
  connect(toTrate.y, gGOV1_Temp.PELEC) annotation (
    Line(points = {{-85.4, -60}, {-80, -60}, {-80, -44}, {-96, -44}, {-96, 48}, {-30, 48}, {-30, 68}}, color = {0, 0, 127}));
  connect(V.y, gGOV1_Power.GOVOUT1) annotation (
    Line(points = {{55, 0}, {58, 0}, {58, -74}, {-26, -74}, {-26, -64}}, color = {0, 0, 127}));
  connect(V.y, gGOV1_Temp.FSR) annotation (
    Line(points = {{55, 0}, {58, 0}, {58, 54}, {-48, 54}, {-48, 74}, {-42, 74}}, color = {0, 0, 127}));
  connect(min_select.yMin, gGOV1_Accel.FSR) annotation (
    Line(points = {{25, 0}, {28, 0}, {28, -20}, {-14, -20}, {-14, -4}, {-18, -4}}, color = {0, 0, 127}));
  connect(min_select.yMin, gGOV1_Power.LVS) annotation (
    Line(points = {{25, 0}, {28, 0}, {28, -70}, {-30, -70}, {-30, -64}}, color = {0, 0, 127}));
  connect(gGOV1_Power.FSRN, min_select.u[1]) annotation (
    Line(points={{-19,-52},{-6,-52},{-6,-4},{4,-4},{4,4.66667}}, color = {0, 0, 127}));
  connect(gGOV1_Temp.FSRT, min_select.u[2]) annotation (
    Line(points = {{-19, 74}, {-6, 74}, {-6, 4}, {4, 4}, {4, 0}}, color = {0, 0, 127}));
  connect(gGOV1_Accel.FSRA, min_select.u[3]) annotation (
    Line(points={{-19,4},{-10,4},{-10,0},{4,0},{4,-4.66667}}, color = {0, 0, 127}));
  annotation (
        Icon(graphics={Rectangle(lineColor = {28, 108, 200}, extent = {{-100, 100}, {100, -100}}),
        Text(textColor = {28, 108, 200}, extent = {{-50, 80}, {10, 40}}, textString = "SPEED"),
        Text(textColor = {28, 108, 200}, extent = {{-50, -40}, {10, -80}}, textString = "PELEC"),
        Text(textColor = {28, 108, 200}, extent = {{30, 20}, {90, -20}}, textString = "PMECH"),
        Text(textColor = {28, 108, 200}, extent = {{-100, 160}, {100, 100}}, textString = "GGOV1")}),
    Documentation(info="<html>
<p>The following documentation is adapted from
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[PSSE-Models], chapter 7.12</a>:</p>
<blockquote>
<p>This is a general purpose Governor/Turbine model that can be used in dynamic studies.
The model can be used to represent many different models such as gas turbines, aeroderivative turbines and diesel engines.
This model represents the usual PSSE implementation of the GGOV1 and a fairly complete review of this model can be found in
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[IEEE2013]</a>.
</p>
<p>
[...]
</p>
<p>
This model is incredibly versatile and can be used to represent different turbine models with different control modes.
The Governor-Turbine frequency control, for example, can have different feedback signals, such as electric power, turbine output, valve stroke or even an isochronous operation.
Isochronous operations are used when the machine operates in an isolated system. Note that, in this case, the permanent droop parameter <code>R</code> should be set to zero.
In addition to that, the parameters can be set so a particular control loop is used.
This model allows the representation of a frequency control system, a temperature control system and an acceleration limiter control system.
</p>
<p>
[...]
</p>
<p>
In order to represent a diesel generator using this model, one should be careful with setting some parameters. For example, a diesel generator needs to have <code>Flag</code> set to 1.
This is because the diesel generator have teir fluid flow proportional on the speed. In addition to that, <code>Teng</code>, which represents the time delay from the engine, should be set to a number greater than 0: <code>15/N + 60/(n N)</code> seconds, with <code>N</code> the engine's speed in rpm and <code>n</code> the number of cylinders firing per revolution (IEEE PES, <em>Dynamic Models for Turbine-Governors in Power System Studies</em>, Technical Report PES-TR1, January 2013, Section 3.1.2.3 and Appendix C).
Finally, the variable <code>Dm</code> should also be set to a number greater than 0. This is because in diesel engines, the maximum power output decreases as speed increases.
</p>
</blockquote>
<p>
The integrators of the speed governor and of the load limiter follow the output of the low value select, as in PSS&reg;E, see
<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.TG.BaseClasses.GGOV1.TrackingIntegrator\">TrackingIntegrator</a>.
They follow it after the limits <code>Vmin</code> and <code>Vmax</code>; the acceleration limiter and the droop feedback
<code>Rselect</code> = -2 take it before these limits. While the acceleration limiter is selected, the fuel stroke moves at the rate
<code>Ka</code> (<code>Aset</code> - acceleration), apart from a term proportional to <code>DELT</code>, see
<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.TG.BaseClasses.GGOV1.AccelerationLimiter\">AccelerationLimiter</a>.
</p>
<p>
The droop <code>R</code> acts on the signal that <code>Rselect</code> chooses. The load reference starts at the value in this table,
as in PSS&reg;E, with <code>Pe0</code> the initial electrical power, in per unit of the turbine rating <code>Trate</code> when it is given:
</p>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr><th>Rselect</th><th>Droop feedback</th><th>Initial load reference</th></tr>
<tr><td>1</td><td>electrical power, after the transducer <code>T_pelec</code></td><td><code>R*Pe0</code></td></tr>
<tr><td>0</td><td>none (isochronous)</td><td>0</td></tr>
<tr><td>-1</td><td>fuel valve stroke (true stroke), after the actuator <code>Tact</code></td><td><code>R*(Pe0/Kturb + Wfnl)</code></td></tr>
<tr><td>-2</td><td>governor output (requested stroke): the low value select, before the limits <code>Vmin</code> and <code>Vmax</code> and the actuator</td><td><code>R*(Pe0/Kturb + Wfnl)</code></td></tr>
</table>
<p>
The model then starts in steady state with every choice, provided that no limit is active at the start: the initial fuel stroke
<code>Pe0/Kturb + Wfnl</code> must not exceed <code>Vmax</code> or the output of the load limiter, nor be below <code>Vmin</code>.
</p>
<h4>Turbine rating Trate</h4>
<p>
With <code>Trate</code> = 0 the parameters are in per unit on the machine base <code>M_b</code>. With <code>Trate</code> &gt; 0 they are in per unit on
the turbine rating, as in PSS&reg;E: the electrical power is converted when it enters the model and the mechanical power when it leaves it,
and everything in between, the initial values included, is in per unit of <code>Trate</code>:
</p>
<blockquote>
<p>electrical power = <code>PELEC*M_b/Trate</code></p>
<p><code>PMECH</code> = (turbine power - <code>Dm*SPEED</code>)<code>*Trate/M_b</code></p>
</blockquote>
<p>
This applies to the droop <code>R</code> with <code>Rselect</code> = 1, the turbine gain <code>Kturb</code>, the damping <code>Dm</code>, the load limit
<code>Ldref</code> and the power controller <code>Kimw</code>. The fuel stroke, the fuel flow with <code>Wfnl</code>, the exhaust temperature and
the valve limits and rates are in per unit of the full fuel stroke, and the speed and the acceleration limiter do not depend on the base.
</p>
<p>
With <code>Trate</code> &gt; 0 give <code>M_b</code> the base of the machine that the governor drives, for example
<code>gGOV1(Trate=80e6, M_b=gENROU.M_b)</code>: the governor does not know it, and without it the simulation stops with an error.
<code>Trate</code> is in W, where PSS&reg;E has MW. The test
<a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1TurbineRating\">GGOV1TurbineRating</a> compares with PSS&reg;E 36.2.1.
</p>
<h4>Transport lag Teng against PSS&reg;E</h4>
<p>
Verified against PSS&reg;E 36.2.1 (its built-in GGOV1) on the network of the test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">Tests.Controls.PSSE.TG.GGOV1</a>, with the
value of <code>Teng</code> changed: a fault from 2.00 s to 2.15 s, loads converted to constant current (P) and constant
admittance (Q), the power flow refined to double precision. Modelica tools: Dymola 2026x Refresh 1, OpenModelica 1.27.1
and System Modeler 15.0, tolerance 1e-8, results every 1 ms. Every comparison is made at the integration
time of PSS&reg;E, the step number times <code>DELT</code>: its printed time, a sum in single precision, is up to 0.4 ms off.
The three tools agree with each other within 1e-6 pu in the differences given below, and within 2.4e-6 pu where the
model has <code>Teng</code> = 0.5 s. Two questions are kept apart:
(a) whether the model matches PSS&reg;E where PSS&reg;E applies the lag as given, and (b) what PSS&reg;E does with a lag longer than it can hold.
</p>
<h5>(a) One-to-one comparison, where PSS&reg;E applies the whole lag</h5>
<p>
PSS&reg;E applies <code>Teng</code> as given only when it is a whole number of its integration steps <code>DELT</code>,
12 at most (part (b)). Two cases meet that at two steps each: <code>Teng</code> = 10 ms at <code>DELT</code> = 1 and 2 ms, and
<code>Teng</code> = 50 ms at <code>DELT</code> = 5 and 6.25 ms. At all four steps PSS&reg;E applies and clears the fault at
exactly 2.00 s and 2.15 s, as the model does, so that the difference between the two PSS&reg;E runs of a case is an effect of the
step alone. The model is compared with the run at the smaller step. Maximum differences in PMECH over 0 to 10 s, in pu:
</p>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr><th></th><th>Teng = 10 ms</th><th>Teng = 50 ms</th></tr>
<tr><td>PSS&reg;E at its two steps, at their common times</td><td>5.7e-6</td><td>2.6e-5</td></tr>
<tr><td>Effect of the lag (PSS&reg;E, Teng against Teng = 0)</td><td>1.2e-3</td><td>5.9e-3</td></tr>
<tr><td>Fixed delay against PSS&reg;E, each tool</td><td>6.7e-6</td><td>4.8e-5</td></tr>
<tr><td>Pade delay against PSS&reg;E, each tool</td><td>6.8e-6</td><td>4.8e-5</td></tr>
</table>
<p>
The difference between the model and PSS&reg;E is more than 100 times smaller than the effect of the lag. With <code>Teng</code> = 50 ms
the difference grows with the step of PSS&reg;E, from 4.8e-5 pu at 5 ms to 7.4e-5 pu at 6.25 ms, as the square of the step does;
most of it is therefore the step of PSS&reg;E and not the model. With these short lags the Pade approximation is as close as
the fixed delay.
</p>
<p>
<img src=\"modelica://OpenIPSL/Resources/images/GGOV1/ggov1_teng_vs_psse.png\" alt=\"PMECH with Teng = 50 ms: PSS/E and the three tools\"/>
</p>
<p>
<em>Teng = 50 ms. Top: PMECH of PSS&reg;E at DELT = 5 ms (markers), of the model with the fixed delay in the three tools, and of
PSS&reg;E without the lag, for scale. Bottom: the difference of each tool to PSS&reg;E, the difference between the
PSS&reg;E runs at 5 and 6.25 ms at their common times, and the effect of the lag, log scale.</em>
</p>
<h5>(b) A limitation of PSS&reg;E: the lag is held to 12 integration steps</h5>
<p>
PSS&reg;E 36.2.1 rounds <code>Teng</code> to a whole number of integration steps and applies 12 steps at most: with
<code>Teng</code> = 0.5 s, 12 ms at <code>DELT</code> = 1 ms and 60 ms at <code>DELT</code> = 5 ms. The limit was measured on
18 runs (<code>DELT</code> from 0.125 to 5 ms, <code>Teng</code> of 10, 50 and 500 ms, each against <code>Teng</code> = 0 at
the same step), the rounding on five runs at <code>DELT</code> = 5 ms: <code>Teng</code> = 52 ms gives the response of
50 ms, 53 ms that of 55 ms, and 61 and 62.5 ms that of 60 ms. PSS&reg;E reports a lag that is too long when the dynamic
simulation starts (&quot;Model GGOV1 ... more than 13 DELT transport delay&quot;) and runs on with the shorter lag; it
does so for 62.5 ms, but not for 61 ms, which it shortens without a message. A lag of 0.5 s would
need <code>DELT</code> of at least 42 ms. The model applies the <code>Teng</code> given, in every tool and with either
delay option; it does not copy the limit, which depends on the integration step and not on the plant. A
comparison with PSS&reg;E therefore needs a <code>Teng</code> of a whole number of steps, 12 at most, as in part (a). Maximum
differences in PMECH, in pu, with <code>Teng</code> = 0.5 s in PSS&reg;E and the fixed delay in the model:
</p>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr><th>PSS&reg;E with Teng = 0.5 s against the model with</th><th>DELT = 1 ms</th><th>DELT = 5 ms</th></tr>
<tr><td>Teng = 0.5 s (the value PSS&reg;E was given), each tool</td><td>3.4e-2</td><td>3.4e-2</td></tr>
<tr><td>Teng = 12 DELT (12 ms; 60 ms), each tool</td><td>5.9e-6 to 6.7e-6</td><td>4.9e-5</td></tr>
</table>
<p>
<img src=\"modelica://OpenIPSL/Resources/images/GGOV1/ggov1_teng_cap_psse.png\" alt=\"PMECH with Teng = 0.5 s: PSS/E against the model with 0.5 s, 12 ms and 60 ms\"/>
</p>
<p>
<em>Teng = 0.5 s in PSS&reg;E, fixed delay in the model. Top: PMECH of PSS&reg;E at DELT = 1 ms and 5 ms (markers), of the model with
Teng = 0.5 s in the three tools (black), and of the model with Teng = 12 ms and 60 ms in OpenModelica. Bottom: the difference of each
PSS&reg;E run to the model with 0.5 s (each tool) and with 12 DELT, log scale. PSS&reg;E follows the model with
12 DELT, not with the Teng it was given.</em>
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
end GGOV1;
