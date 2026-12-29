within OpenIPSL.Electrical.Controls.PSSE.ES;
model AC7B "AC7B Excitation System [IEEE2016]"
  extends OpenIPSL.Electrical.Controls.PSSE.ES.BaseClasses.BaseExciter;
  import OpenIPSL.Electrical.Controls.PSSE.ES.BaseClasses.invFEX;
  import OpenIPSL.NonElectrical.Functions.SE;
  parameter Types.Time T_R "Filter time constant ";
  parameter Types.PerUnit K_PR "Voltage regulator proportional gain";
  parameter Types.PerUnit K_IR "Voltage regulator integral gain";
  parameter Types.PerUnit K_DR "Voltage regulator derivative gain";
  parameter Types.Time T_DR "Lag time constant ";
  parameter Types.PerUnit V_RMIN "Minimum voltage regulator output";
  parameter Types.PerUnit V_RMAX "Maximum voltage regulator output";
  parameter Types.PerUnit K_PA "Voltage regulator proportional gain";
  parameter Types.PerUnit K_IA "Voltage regulator integral gain";
  parameter Types.PerUnit VA_MIN "Minimum voltage regulator output";
  parameter Types.PerUnit VA_MAX "Maximum voltage regulator output";
  parameter Types.PerUnit K_P "Potential circuit gain coefficient";
  parameter Types.PerUnit K_L "Exciter field voltage lower limit parameter";
  parameter Types.Time T_E "Exciter time constant, integration rate associated with exciter
  control ";
  parameter Types.PerUnit K_C "Rectifier loading factor proportional to commutating reactance";
  parameter Types.PerUnit K_D "Demagnetizing factor, a function of exciter alternator
reactances";
  parameter Types.PerUnit K_E "Exciter constant related to self-excited field";
  parameter Types.PerUnit K_F1 "Excitation control system stabilizer gain";
  parameter Types.PerUnit K_F2 "Excitation control system stabilizer gain";
  parameter Types.PerUnit K_F3 "Excitation control system stabilizer gain";
  parameter Types.Time T_F3 "Excitation control system stabilizer time constant ";
  parameter Types.PerUnit VE_MIN "Minimum exciter voltage output";
  parameter Types.PerUnit VFE_MAX "Exciter field current limit reference";
  parameter Types.PerUnit E_1 "Exciter alternator output voltages back of commutating
  reactance at which saturation is defined";
  parameter Types.PerUnit S_EE_1 "Exciter saturation function value at the corresponding exciter
  voltage, E1, back of commutating reactance";
  parameter Types.PerUnit E_2 "Exciter alternator output voltages back of commutating
  reactance at which saturation is defined";
  parameter Types.PerUnit S_EE_2 "Exciter saturation function value at the corresponding exciter
    voltage, E2, back of commutating reactance";

  Modelica.Blocks.Continuous.Derivative imDerivativeLag(
    k=K_F3,
    T=T_F3,
    y_start=0,
    initType=Modelica.Blocks.Types.Init.InitialOutput)
    annotation (Placement(transformation(extent={{-54,-114},{-74,-94}})));
  Modelica.Blocks.Math.Add3 add3_2
    annotation (Placement(transformation(extent={{-114,36},{-94,56}})));
  OpenIPSL.NonElectrical.Continuous.SimpleLag
                                     TransducerDelay(
    K=1,
    T=T_R,
    y_start=ECOMP0,
    y(start=1))
    annotation (Placement(transformation(extent={{-168,-10},{-148,10}})));
  Modelica.Blocks.Math.Add add1(k2=-1)
    annotation (Placement(transformation(extent={{20,100},{40,120}})));
  Modelica.Blocks.Math.Add add annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-6,46})));
  Modelica.Blocks.Math.Gain gain1(k=K_F2) annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={16,-44})));
  Modelica.Blocks.Math.Gain gain2(k=K_F1) annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-6,-70})));
  Modelica.Blocks.Math.Product product
    annotation (Placement(transformation(extent={{174,100},{194,120}})));
  Modelica.Blocks.Math.Gain gain4(k=K_P)
    annotation (Placement(transformation(extent={{106,130},{126,150}})));
  OpenIPSL.Electrical.Controls.PSSE.ES.BaseClasses.RotatingExciterWithDemagnetizationVarLim
    rotatingExciterWithDemagnetizationVarLim(
    T_E=T_E,
    K_E=K_E,
    E_1=E_1,
    E_2=E_2,
    S_EE_1=S_EE_1,
    S_EE_2=S_EE_2,
    Efd0=VE0,
    K_D=K_D,
    EFD(start=invFEX(K_C=K_C, Efd0=max(E_1, 1), Ifd0=max(E_1, 1))),
    outMax(start=VFE_MAX))
             annotation (Placement(transformation(extent={{52,-50},{82,-20}})));
  Modelica.Blocks.Sources.Constant lowLim(k=VE_MIN)
    annotation (Placement(transformation(extent={{116,-16},{96,4}})));
  Modelica.Blocks.Sources.Constant FEMAX(k=VFE_MAX)
    annotation (Placement(transformation(extent={{-74,-24},{-54,-4}})));
  Modelica.Blocks.Math.Add DiffV2(k2=-1)
    annotation (Placement(transformation(extent={{-38,-34},{-18,-14}})));
  OpenIPSL.NonElectrical.Functions.ImSE
                               se1(
    SE1=S_EE_1,
    SE2=S_EE_2,
    E1=E_1,
    E2=E_2) annotation (Placement(transformation(
        extent={{-9,-6},{9,6}},
        rotation=180,
        origin={157,30})));
  Modelica.Blocks.Sources.Constant const(k=K_E)
    annotation (Placement(transformation(extent={{10,-10},{-10,10}},
        origin={162,0})));
  Modelica.Blocks.Math.Add DiffV3
    annotation (Placement(transformation(extent={{114,18},{94,38}})));
  NonElectrical.Nonlinear.Div0block division annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={52,6})));
  Modelica.Blocks.Math.Gain gain5(k=K_D) annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-28,-150})));
  Modelica.Blocks.Interfaces.RealInput VT annotation (Placement(transformation(
          extent={{-122,68},{-100,90}}), iconTransformation(extent={{-122,68},{-100,
            90}})));
  Modelica.Blocks.Math.Add add3(k2=-1)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-72,70})));
  NonElectrical.Continuous.PID_No_Windup pID_No_Windup(
    K_P=K_PR,
    K_I=K_IR,
    K_D=K_DR,
    T_D=T_DR,
    V_RMAX=V_RMAX,
    V_RMIN=V_RMIN,
    y_start_int=y_start_int_PID)
    annotation (Placement(transformation(extent={{-56,92},{-10,130}})));
  Modelica.Blocks.Nonlinear.VariableLimiter variableLimiter annotation (
      Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=180,
        origin={120,64})));
  Modelica.Blocks.Sources.Constant Upper_Limit(k=Modelica.Constants.inf)
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={180,82})));
  Modelica.Blocks.Math.Gain gain(k=-K_L) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={172,46})));
  OpenIPSL.Electrical.Controls.PSSE.ES.BaseClasses.RectifierCommutationVoltageDrop
    rectifierCommutationVoltageDrop(K_C=K_C)
    annotation (Placement(transformation(extent={{150,-68},{184,-34}})));

  NonElectrical.Continuous.PI_No_Windup pI_No_Windup(
    K_P=K_PA,
    K_I=K_IA,
    V_RMAX=VA_MAX,
    V_RMIN=VA_MIN,
    y_start_int=y_start_int_PI)
    annotation (Placement(transformation(extent={{66,88},{104,120}})));
protected
parameter Real VA0(fixed=false);
parameter Real VR0(fixed=false);
parameter Real VFE0(fixed=false);
parameter Real Ifd0(fixed=false);
parameter Real VE0(fixed=false);
parameter Real VT0(fixed=false);
parameter Real Efd0(fixed=false);
parameter Real y_start_int_PID(fixed=false);
parameter Real y_start_int_PI(fixed=false);

initial equation
  // Finding initial value of excitation voltage, VE0, via going through conditions of FEX function
  VE0 = invFEX(
    K_C=K_C,
    Efd0=Efd0,
    Ifd0=Ifd0);
  // Case IN>0 not checked because it will be resolved in the next iteration
  VFE0 = VE0*(SE(
    VE0,
    S_EE_1,
    S_EE_2,
    E_1,
    E_2) + K_E) + Ifd0*K_D;
  VA0 = VFE0/(K_P*VT0);
  VR0 = Efd0*K_F1 + VFE0*K_F2;
  V_REF = ECOMP0;
  VT0 = VT;
  Ifd0 = XADIFD;
  y_start_int_PID = VR0;
  y_start_int_PI = VA0;

equation
  connect(DiffV.u2, TransducerDelay.y) annotation (Line(points={{-122,-6},{-134,
          -6},{-134,0},{-147,0}}, color={0,0,127}));
  connect(TransducerDelay.u, ECOMP)
    annotation (Line(points={{-170,0},{-200,0}}, color={0,0,127}));
  connect(gain1.y, add.u2)
    annotation (Line(points={{16,-33},{16,16},{0,16},{0,34}},
                                                 color={0,0,127}));
  connect(add.y, add1.u2) annotation (Line(points={{-6,57},{-6,104},{18,104}},
                    color={0,0,127}));
  connect(product.u1, gain4.y) annotation (Line(points={{172,116},{172,128},{127,
          128},{127,140}}, color={0,0,127}));
  connect(gain2.y, add.u1) annotation (Line(points={{-6,-59},{-6,-12},{-12,-12},
          {-12,34}}, color={0,0,127}));
  connect(FEMAX.y,DiffV2. u1) annotation (Line(points={{-53,-14},{-40,-14},{-40,
          -18}}, color={0,0,127}));
  connect(gain5.y, DiffV2.u2) annotation (Line(points={{-28,-139},{-28,-94},{-44,
          -94},{-44,-30},{-40,-30}},
                 color={0,0,127}));
  connect(se1.VE_OUT, DiffV3.u1) annotation (Line(points={{147.46,30},{132,30},{
          132,34},{116,34}}, color={0,0,127}));
  connect(const.y, DiffV3.u2) annotation (Line(points={{151,0},{136,0},{136,22},
          {116,22}},color={0,0,127}));
  connect(DiffV2.y, division.u1) annotation (Line(points={{-17,-24},{22,-24},{22,
          46},{58,46},{58,18}},
                            color={0,0,127}));
  connect(DiffV3.y, division.u2)
    annotation (Line(points={{93,28},{46,28},{46,18}}, color={0,0,127}));
  connect(rectifierCommutationVoltageDrop.V_EX,
    rotatingExciterWithDemagnetizationVarLim.EFD) annotation (Line(points={{148.3,
          -51},{146,-51},{146,-48},{138,-48},{138,-34},{118,-34},{118,-35},{83.875,
          -35}}, color={0,0,
          127}));
  connect(gain2.u, EFD) annotation (Line(points={{-6,-82},{196,-82},{196,0},{210,
          0}}, color={0,0,127}));
  connect(rotatingExciterWithDemagnetizationVarLim.V_FE, gain1.u) annotation (
      Line(points={{50.125,-44.375},{50.125,-52},{50,-52},{50,-60},{16,-60},{16,
          -56}}, color={0,0,127}));
  connect(VOTHSG, add3_2.u1) annotation (Line(points={{-200,90},{-124,90},{-124,
          54},{-116,54}}, color={0,0,127}));
  connect(VUEL, add3_2.u2) annotation (Line(points={{-130,-200},{-130,-78},{-128,
          -78},{-128,46},{-116,46}}, color={0,0,127}));
  connect(DiffV.y, add3_2.u3) annotation (Line(points={{-99,0},{-94,0},{-94,22},
          {-124,22},{-124,38},{-116,38}}, color={0,0,127}));
  connect(add3_2.y, add3.u1) annotation (Line(points={{-93,46},{-78,46},{-78,58}},
                     color={0,0,127}));
  connect(imDerivativeLag.y, add3.u2) annotation (Line(points={{-75,-104},{-82,-104},
          {-82,10},{-66,10},{-66,58}},
                              color={0,0,127}));
  connect(VT, gain4.u) annotation (Line(points={{-111,79},{-96,79},{-96,140},{104,
          140}}, color={0,0,127}));
  connect(gain.u, rotatingExciterWithDemagnetizationVarLim.V_FE) annotation (
      Line(points={{184,46},{190,46},{190,18},{126,18},{126,-60},{50.125,-60},{50.125,
          -44.375}}, color={0,0,127}));
  connect(product.y, variableLimiter.u) annotation (Line(points={{195,110},{198,
          110},{198,64},{132,64}}, color={0,0,127}));
  connect(pID_No_Windup.y, add1.u1) annotation (Line(points={{-7.7,111},{6,111},
          {6,116},{18,116}}, color={0,0,127}));
  connect(imDerivativeLag.u, gain1.u) annotation (Line(points={{-52,-104},{50,-104},
          {50,-60},{16,-60},{16,-56}}, color={0,0,127}));
  connect(Upper_Limit.y, variableLimiter.limit1) annotation (Line(points={{169,82},
          {152,82},{152,72},{132,72}}, color={0,0,127}));
  connect(gain.y, variableLimiter.limit2) annotation (Line(points={{161,46},{152,
          46},{152,56},{132,56}}, color={0,0,127}));
  connect(se1.VE_IN, rotatingExciterWithDemagnetizationVarLim.EFD) annotation (
      Line(points={{166.9,30},{182,30},{182,-20},{138,-20},{138,-34},{118,-34},{
          118,-35},{83.875,-35}}, color={0,0,127}));
  connect(lowLim.y, rotatingExciterWithDemagnetizationVarLim.outMin)
    annotation (Line(points={{95,-6},{92,-6},{92,-23.75},{83.875,-23.75}},
        color={0,0,127}));
  connect(division.y, rotatingExciterWithDemagnetizationVarLim.outMax)
    annotation (Line(points={{52,-5},{52,-14},{50.125,-14},{50.125,-23.75}},
        color={0,0,127}));
  connect(rectifierCommutationVoltageDrop.EFD, EFD) annotation (Line(points={{185.7,
          -51},{196,-51},{196,0},{210,0}}, color={0,0,127}));
  connect(gain5.u, XADIFD) annotation (Line(points={{-28,-162},{-28,-172},{80,
          -172},{80,-200}}, color={0,0,127}));
  connect(rotatingExciterWithDemagnetizationVarLim.XADIFD, XADIFD) annotation (
      Line(points={{67,-51.875},{67,-146},{80,-146},{80,-200}}, color={0,0,127}));
  connect(rectifierCommutationVoltageDrop.XADIFD, XADIFD) annotation (Line(
        points={{167,-69.7},{167,-172},{80,-172},{80,-200}}, color={0,0,127}));
  connect(variableLimiter.y, rotatingExciterWithDemagnetizationVarLim.I_C)
    annotation (Line(points={{109,64},{68,64},{68,60},{32,60},{32,-35},{50.125,
          -35}}, color={0,0,127}));
  connect(pI_No_Windup.y, product.u2) annotation (Line(points={{105.9,104},{172,
          104}}, color={0,0,127}));
  connect(add1.y, pI_No_Windup.u)
    annotation (Line(points={{41,110},{46,110},{46,104},{62.2,104}},
                                                 color={0,0,127}));
  connect(add3.y, pID_No_Windup.u) annotation (Line(points={{-72,81},{-72,111},{
          -60.6,111}}, color={0,0,127}));
  annotation (Diagram(coordinateSystem(extent={{-200,-200},{200,160}})),
      Icon(graphics={ Text(
          extent={{-96,-60},{-26,-80}},
          textColor={28,108,200},
          textString="

          "), Text(
          extent={{-104,90},{-22,70}},
          textColor={28,108,200},
          textString="ETERM"),
        Text(
          extent={{-74,140},{70,98}},
          textColor={28,108,200},
          textString="AC7B")}),
        Documentation(revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\"><tr>
<td><p>Reference</p></td>
<td><p>IEEE 421.5 2016 AC7B Excitation System (PSS/E Manual)</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-29</p></td>
</tr>
<tr>
<td><p>Revisions</p></td>
<td><p>2026-12-29: the two divisions of the model are protected against a zero divisor with
<code>Div0block</code>: <code>K_C*XADIFD/VE</code> in <code>rectifierCommutationVoltageDrop</code>, and the upper
limit <code>(VFE_MAX - K_D*XADIFD)/(K_E + SE(VE))</code> of the exciter voltage <code>VE</code> in
<code>division</code>. A <code>VE</code> of 0 makes the first divisor 0, and the second as well when
<code>K_E = 0</code>. Dymola 2026x reported the first at the start of CampusA's <code>GUnitTest.CTG2</code> and
recovered; with <code>K_E = 0</code> the model did not start in Dymola and OpenModelica. A divisor of at least
<code>Modelica.Constants.small</code> in magnitude gives the same result as before. The parameter
<code>max_lim0</code>, unused since 2026-12-12, is removed with its initial equation. <code>EFD</code> of
<code>rotatingExciterWithDemagnetizationVarLim</code> starts from <code>invFEX(K_C, 1, 1)</code> when
<code>E_1</code> is below 1 pu, as it is without saturation data, where <code>invFEX(K_C, E_1, E_1)</code> would
start it at 0. With the changes of 2026-12-12 and of this date, in the simulated models that use <code>AC7B</code>
the field voltage moved by at most 2.7e-4 pu (OpenModelica 1.27.1, DASSL at a tolerance of 1e-6, CampusA's
<code>GUnitTest.CTG2</code>) and in Dymola 2026x by at most 1.5e-11 pu. The exception is
OpenModelica's <code>GUnitTest.STG2</code>: after the fault its field voltage now settles at 1.48 pu, as in Dymola
and as OpenModelica's own run of the earlier version does at tolerances of 1e-5 and 1e-7, where at 1e-6 it stayed
at 2.80 pu.</p>
<p>2026-12-12: three start values no longer come from parameters that are computed at initialization.
The output <code>y</code> of <code>TransducerDelay</code> starts from 1 pu (before: <code>ECOMP0</code>),
<code>EFD</code> of <code>rotatingExciterWithDemagnetizationVarLim</code> from the estimate
<code>invFEX(K_C, E_1, E_1)</code> (before: <code>VE0</code>), the exciter voltage that gives the field voltage
<code>E_1</code> with a field current of the same value, and its <code>outMax</code> from the parameter
<code>VFE_MAX</code> (before: <code>max_lim0</code>). <code>ECOMP0</code>, <code>VE0</code> and <code>max_lim0</code>
are computed from the terminal voltage and the field current at t = 0, so they are solved in the same nonlinear block
of initial equations as the network, the machine and these three variables, and Wolfram System Modeler 15.0 refuses
a start value computed in the block of the variable it starts. The new values come from the exciter's data and are
known before that block. The initial field voltage <code>Efd0</code> is not used: a tool can evaluate the start value
while <code>Efd0</code> is still 0, and with the divisions protected Dymola then started CTG2 with no field voltage
(0 instead of 2.443 pu). A field voltage is no start value for <code>EFD</code> by itself either: with
<code>K_C</code> above 1 it puts the input of <code>FEX</code> above 1, where <code>FEX</code> is 0 and flat, and
Modelon Impact does not initialize a test with <code>K_C = 1.1</code> from <code>Efd0</code>. A start value is only
the first guess of the solver, and these three change no equation: at t = 0 the output of
<code>TransducerDelay</code> is still <code>ECOMP</code>, the integrator of the exciter is still set to
<code>VE0</code> within its limits, and <code>outMax</code> is still computed from <code>VFE_MAX</code>. The solution
of the model stays the same, but a tool can reach it along another path, so its results can still differ by its
numerical error.</p></td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p>Giuseppe Laera, ALSETLab, RPI Rensselaer Polytechnic Institute</p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"));
end AC7B;
