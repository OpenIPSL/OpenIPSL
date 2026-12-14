within OpenIPSL.Electrical.Renewables.PSSE.ElectricalController;
model REECB1 "Electrical control model for large scale photovoltaic"
  extends
    OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses.BaseREECB(
     Iqcmd, Ipcmd);

  parameter OpenIPSL.Types.PerUnit Vdip = -99 "Low voltage threshold of a voltage dip, during which states are held (0.85 - 0.9)";
  parameter OpenIPSL.Types.PerUnit Vup = 99 "High voltage threshold of a voltage dip, during which states are held (>1.1)";
  parameter OpenIPSL.Types.Time Trv = 0 "Filter time constant for voltage measurement (0.01 - 0.02)";
  parameter OpenIPSL.Types.PerUnit dbd1 = -0.05 "Voltage error dead band lower threshold (-0.1 - 0)";
  parameter OpenIPSL.Types.PerUnit dbd2 = 0.05 "Voltage error dead band upper threshold (0 - 0.1)";
  parameter Real Kqv = 0 "Reactive current injection gain during over and undervoltage conditions (0 - 10)";
  parameter OpenIPSL.Types.PerUnit Iqh1 = 1.05 "Upper limit on reactive current injection Iqinj (1 - 1.1)";
  parameter OpenIPSL.Types.PerUnit Iql1 = -1.05 "Lower limit on reactive current injection Iqinj (-1.1 - 1)";
  parameter OpenIPSL.Types.PerUnit vref0 = 1 "User defined voltage reference (0.95 - 1.05)";
  parameter OpenIPSL.Types.Time Tp = 0.05 "Filter time constant for electrical power (0.01 - 0.1)";
  parameter OpenIPSL.Types.PerUnit Qmax = 0.4360 "Upper limits of the limit for reactive power regulator (0.4 - 1.0)";
  parameter OpenIPSL.Types.PerUnit Qmin = -0.4360 "Lower limits of the limit for reactive power regulator (-1.0 - -0.4)";
  parameter OpenIPSL.Types.PerUnit Vmax = 1.1 "Maximum limit for voltage control (1.05 - 1.1)";
  parameter OpenIPSL.Types.PerUnit Vmin = 0.9 "Lower limits of input signals (0.9 - 0.95)";
  parameter Real Kqp = 0 "Reactive power regulator proportional gain (No predefined range)";
  parameter Real Kqi = 0.1 "Reactive power regulator integral gain (No predefined range)";
  parameter Real Kvp = 0 "Voltage regulator proportional gain (No predefined range)";
  parameter Real Kvi = 40 "Voltage regulator integral gain (No predefined range)";
  parameter OpenIPSL.Types.Time Tiq = 0.02 "Time constant on lag delay (0.01 - 0.02)";
  parameter Real dPmax = 99 "Power reference maximum ramp rate (No predefined range)";
  parameter Real dPmin = -99 "Lower limits of input signals (No predefined range)";
  parameter OpenIPSL.Types.PerUnit Pmax = 1 "Maximum power limit";
  parameter OpenIPSL.Types.PerUnit Pmin = 0 "Minimum power limit";
  parameter OpenIPSL.Types.PerUnit Imax = 1.82 "Maximum limit on total converter current (1.1 - 1.3)";
  parameter OpenIPSL.Types.Time Tpord = 0.02 "Power filter time constant (0.01 - 0.02) ";

  Integer Voltage_dip;

  Modelica.Blocks.Sources.BooleanConstant PfFlag_logic(k=pfflag)
    annotation (Placement(transformation(extent={{-236,20},{-216,40}})));
  Modelica.Blocks.Logical.Switch PfFlag
    "Constant Q (False) or PF (True) local control."
    annotation (Placement(transformation(extent={{-196,56},{-176,76}})));
  Modelica.Blocks.Nonlinear.Limiter limiter1(uMax=Qmax, uMin=Qmin)
    annotation (Placement(transformation(extent={{-162,56},{-142,76}})));
  Modelica.Blocks.Math.Add add1(k2=-1)
    annotation (Placement(transformation(extent={{-132,50},{-112,70}})));
  BaseClasses.PIwithNoVariableLimiter pI_No_Windup_notVariable(
    K_P=Kqp,
    K_I=Kqi,
    V_RMAX=Vmax,
    V_RMIN=Vmin,
    y_start=V0)
    annotation (Placement(transformation(extent={{-84,52},{-64,72}})));
  Modelica.Blocks.Sources.BooleanExpression VLogic(y=Voltage_dip == 1) "True during a voltage dip"
    annotation (Placement(transformation(extent={{-124,84},{-104,104}})));
  Modelica.Blocks.Sources.BooleanConstant Vflag_logic(k=vflag)
    annotation (Placement(transformation(extent={{-58,-10},{-38,10}})));
  Modelica.Blocks.Logical.Switch VFlag
    "Constant Q (False) or PF (True) local control."
    annotation (Placement(transformation(extent={{-2,44},{18,64}})));
  Modelica.Blocks.Nonlinear.Limiter limiter3(uMax=Vmax, uMin=Vmin)
    annotation (Placement(transformation(extent={{28,44},{48,64}})));
  Modelica.Blocks.Math.Add add4(k2=-1)
    annotation (Placement(transformation(extent={{60,44},{80,64}})));
  Modelica.Blocks.Sources.RealExpression Vt_filt2(y=simpleLag.y)
    annotation (Placement(transformation(extent={{80,44},{60,24}})));
  BaseClasses.PIwithVariableLimiter pI_No_Windup(
    K_P=Kvp,
    K_I=Kvi,
    y_start=-Iq0)
    annotation (Placement(transformation(extent={{104,46},{144,86}})));
  Modelica.Blocks.Sources.RealExpression frzState1(y=if Voltage_dip == 1 then 0
         else 1) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        origin={30,-6})));
  Modelica.Blocks.Sources.RealExpression IQMAX_(y=ccl.Iqmax) annotation (
      Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=180,
        origin={172,104})));
  Modelica.Blocks.Sources.RealExpression IQMIN_(y=ccl.Iqmin) annotation (
      Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={172,24})));
  Modelica.Blocks.Logical.Switch QFlag
    annotation (Placement(transformation(extent={{200,4},{220,24}})));
  Modelica.Blocks.Sources.BooleanConstant QFLAG(k=qflag)
    annotation (Placement(transformation(extent={{160,-14},{180,6}})));
  Modelica.Blocks.Math.Add add6(k2=+1)
    annotation (Placement(transformation(extent={{230,70},{250,90}})));
  Modelica.Blocks.Nonlinear.VariableLimiter variableLimiter
    annotation (Placement(transformation(extent={{264,70},{284,90}})));
  Modelica.Blocks.Sources.RealExpression IQMIN(y=ccl.Iqmin)
    annotation (Placement(transformation(extent={{284,70},{264,50}})));
  Modelica.Blocks.Sources.RealExpression IQMAX(y=ccl.Iqmax)
    annotation (Placement(transformation(extent={{284,94},{264,114}})));
  Modelica.Blocks.Math.Add add7(k2=-1)
    annotation (Placement(transformation(extent={{54,-86},{74,-66}})));
  Modelica.Blocks.Continuous.Integrator integrator2(k=1/Tiq, y_start=-Iq0)
    annotation (Placement(transformation(extent={{134,-80},{154,-60}})));
  Modelica.Blocks.Math.Product product4
    annotation (Placement(transformation(extent={{98,-80},{118,-60}})));
  Modelica.Blocks.Sources.RealExpression Vt_filt1(y=simpleLag.y)
    annotation (Placement(transformation(extent={{-66,-100},{-46,-80}})));
  Modelica.Blocks.Nonlinear.Limiter limiter4(uMax=Modelica.Constants.inf, uMin=0.01)
    annotation (Placement(transformation(extent={{-26,-100},{-6,-80}})));
  Modelica.Blocks.Math.Division division
    annotation (Placement(transformation(extent={{14,-80},{34,-60}})));
  Modelica.Blocks.Nonlinear.VariableLimiter variableLimiter1
    annotation (Placement(transformation(extent={{54,-180},{74,-160}})));
  Modelica.Blocks.Sources.RealExpression IPMAX(y=ccl.Ipmax) annotation (
      Placement(transformation(
        extent={{10,-10},{-10,10}},
        origin={64,-140})));
  Modelica.Blocks.Sources.RealExpression IPMIN(y=ccl.Ipmin)
    annotation (Placement(transformation(extent={{74,-210},{54,-190}})));
  NonElectrical.Continuous.SimpleLag simpleLag(
    K=1,
    T=Trv,
    y_start=V0)
    annotation (Placement(transformation(extent={{-286,150},{-266,170}})));
  Modelica.Blocks.Math.Add add(k1=-1)
    annotation (Placement(transformation(extent={{-246,144},{-226,164}})));
  Modelica.Blocks.Nonlinear.Limiter limiter(uMax=Iqh1, uMin=Iql1)
    annotation (Placement(transformation(extent={{-126,144},{-106,164}})));
  Modelica.Blocks.Sources.RealExpression VREF0(y=Vref0)
    annotation (Placement(transformation(extent={{-286,120},{-266,140}})));
  Modelica.Blocks.Nonlinear.DeadZone dbd1_dbd2(uMax=dbd2, uMin=dbd1)
    annotation (Placement(transformation(extent={{-206,144},{-186,164}})));
  Modelica.Blocks.Math.Gain gain2(k=Kqv)
    annotation (Placement(transformation(extent={{-166,144},{-146,164}})));
  NonElectrical.Continuous.SimpleLag simpleLag1(
    K=1,
    T=Tp,
    y_start=p00)
    annotation (Placement(transformation(extent={{-266,70},{-246,90}})));
  Modelica.Blocks.Math.Tan tan1
    annotation (Placement(transformation(extent={{-266,60},{-246,40}})));
  Modelica.Blocks.Math.Product product1
    annotation (Placement(transformation(extent={{-236,64},{-216,84}})));
  Modelica.Blocks.Sources.RealExpression PFAREF(y=pfangle)
    annotation (Placement(transformation(extent={{10,-10},{-10,10}},
        rotation=180,
        origin={-286,50})));
  Modelica.Blocks.Math.Division division1
    annotation (Placement(transformation(extent={{-72,-180},{-52,-160}})));
  Modelica.Blocks.Nonlinear.Limiter limiter5(uMax=Modelica.Constants.inf, uMin=0.01)
    annotation (Placement(transformation(extent={{-132,-220},{-112,-200}})));
  Modelica.Blocks.Math.Add add8(k2=-1)
    annotation (Placement(transformation(extent={{-276,-176},{-256,-156}})));
  Modelica.Blocks.Nonlinear.Limiter limiter7(uMax=dPmax, uMin=dPmin)
    annotation (Placement(transformation(extent={{-240,-176},{-220,-156}})));
  Modelica.Blocks.Continuous.Integrator integrator3(k=1/Tpord, y_start=Ip0*V0)
    annotation (Placement(transformation(extent={{-152,-176},{-132,-156}})));
  Modelica.Blocks.Nonlinear.Limiter limiter8(uMax=Pmax, uMin=Pmin)
    annotation (Placement(transformation(extent={{-112,-176},{-92,-156}})));
  Modelica.Blocks.Sources.RealExpression Vt_filt3(y=simpleLag.y)
    annotation (Placement(transformation(extent={{-198,-220},{-178,-200}})));
  OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses.CurrentLimitLogicREECB
    ccl(
    start_ii=-Iq0,
    start_ir=Ip0,
    Imax=Imax)
    annotation (Placement(transformation(extent={{260,-40},{280,-20}})));
  Modelica.Blocks.Sources.BooleanConstant Pqflag_logic(k=pqflag)
    annotation (Placement(transformation(extent={{220,-40},{240,-20}})));

  Modelica.Blocks.Sources.RealExpression frzState2(y=if Voltage_dip == 1 then 0
         else 1) annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        origin={-230,-130})));
  Modelica.Blocks.Math.Product product6
    annotation (Placement(transformation(extent={{-190,-176},{-170,-156}})));
  Modelica.Blocks.Sources.RealExpression VBIAS(y=Vbias0)
    annotation (Placement(transformation(extent={{-100,-46},{-80,-26}})));
  Modelica.Blocks.Math.Add add3 "Reference of the voltage PI with vflag = false"
    annotation (Placement(transformation(extent={{-58,-52},{-38,-32}})));
protected
  parameter Real pfaref = p00/sqrt(p00^2 +q00^2) "Power Factor of choice.";
  parameter OpenIPSL.Types.Angle pfangle = if q00 > 0 then acos(pfaref) else -acos(pfaref);
  parameter OpenIPSL.Types.PerUnit Ip0(fixed=false);
  parameter OpenIPSL.Types.PerUnit Iq0(fixed=false);
  parameter OpenIPSL.Types.PerUnit V0(fixed=false);
  parameter OpenIPSL.Types.PerUnit p00(fixed=false);
  parameter OpenIPSL.Types.PerUnit q00(fixed=false);
  parameter OpenIPSL.Types.PerUnit Vref0 = if (vref0 > 0 or vref0 < 0) then vref0 else V0;
  parameter OpenIPSL.Types.PerUnit Vbias0 = if pfflag then 0 else V0 - q00
    "Added to the reactive power reference with vflag = false: the voltage reference then starts at V0 for pfflag = false and Qext = q0 at the start; 0 with pfflag = true";

initial equation

  Ip0 = ip0;
  Iq0 = iq0;
  V0 = v0;
  p00 = p0;
  q00 = q0;

equation

  Voltage_dip = if Vt<Vdip or Vt>Vup then 1 else 0;
  connect(simpleLag.y,add. u1) annotation (Line(points={{-265,160},{-248,160}},
                            color={0,0,127}));
  connect(VREF0.y,add. u2) annotation (Line(points={{-265,130},{-252,130},{-252,
          148},{-248,148}},color={0,0,127}));
  connect(dbd1_dbd2.y,gain2. u)
    annotation (Line(points={{-185,154},{-168,154}}, color={0,0,127}));
  connect(add.y,dbd1_dbd2. u)
    annotation (Line(points={{-225,154},{-208,154}}, color={0,0,127}));
  connect(gain2.y,limiter. u)
    annotation (Line(points={{-145,154},{-128,154}},
                                                 color={0,0,127}));
  connect(simpleLag1.y,product1. u1)
    annotation (Line(points={{-245,80},{-238,80}}, color={0,0,127}));
  connect(tan1.y,product1. u2) annotation (Line(points={{-245,50},{-238,50},{-238,
          68}}, color={0,0,127}));
  connect(Pe,simpleLag1. u)
    annotation (Line(points={{-320,80},{-268,80}}, color={0,0,127}));
  connect(PFAREF.y,tan1. u)
    annotation (Line(points={{-275,50},{-268,50}}, color={0,0,127}));
  connect(Qext,PfFlag. u3) annotation (Line(points={{-320,-80},{-202,-80},{-202,
          58},{-198,58}},
                       color={0,0,127}));
  connect(product1.y,PfFlag. u1)
    annotation (Line(points={{-215,74},{-198,74}}, color={0,0,127}));
  connect(PfFlag_logic.y,PfFlag. u2) annotation (Line(points={{-215,30},{-206,30},
          {-206,66},{-198,66}}, color={255,0,255}));
  connect(PfFlag.y,limiter1. u)
    annotation (Line(points={{-175,66},{-164,66}}, color={0,0,127}));
  connect(limiter1.y,add1. u1)
    annotation (Line(points={{-141,66},{-134,66}}, color={0,0,127}));
  connect(Qgen,add1. u2) annotation (Line(points={{-320,0},{-134,0},{-134,54}},
        color={0,0,127}));
  connect(add1.y, pI_No_Windup_notVariable.u) annotation (Line(points={{-111,60},{-98,60},{-98,56},{-86,56}},
        color={0,0,127}));
  connect(VLogic.y, pI_No_Windup_notVariable.voltage_dip) annotation (Line(points={{-103,94},{-94,94},{-94,68},
          {-86,68}}, color={255,0,255}));
  connect(pI_No_Windup_notVariable.y, VFlag.u1)
    annotation (Line(points={{-63,62},{-4,62}}, color={0,0,127}));
  connect(Vflag_logic.y,VFlag. u2) annotation (Line(points={{-37,0},{-14,0},{-14,
          54},{-4,54}}, color={255,0,255}));
  connect(limiter3.y,add4. u1) annotation (Line(points={{49,54},{54,54},{54,60},
          {58,60}}, color={0,0,127}));
  connect(Vt_filt2.y,add4. u2) annotation (Line(points={{59,34},{54,34},{54,48},
          {58,48}}, color={0,0,127}));
  connect(VFlag.y,limiter3. u)
    annotation (Line(points={{19,54},{26,54}}, color={0,0,127}));
  connect(add4.y, pI_No_Windup.u)
    annotation (Line(points={{81,54},{100,54}}, color={0,0,127}));
  connect(VLogic.y, pI_No_Windup.voltage_dip) annotation (Line(points={{-103,94},{90,94},{90,78},{100,78}},
        color={255,0,255}));
  connect(IQMAX_.y, pI_No_Windup.limit1) annotation (Line(points={{161,104},{136,104},{136,90}},
        color={0,0,127}));
  connect(pI_No_Windup.y, QFlag.u1) annotation (Line(points={{146,66},{190,66},{190,22},{198,22}},
        color={0,0,127}));
  connect(QFLAG.y,QFlag. u2) annotation (Line(points={{181,-4},{186,-4},{186,14},
          {198,14}}, color={255,0,255}));
  connect(IQMIN_.y, pI_No_Windup.limit2) annotation (Line(points={{161,24},{136,24},{136,42}},
        color={0,0,127}));
  connect(add6.y,variableLimiter. u)
    annotation (Line(points={{251,80},{262,80}}, color={0,0,127}));
  connect(IQMIN.y,variableLimiter. limit2) annotation (Line(points={{263,60},{256,
          60},{256,72},{262,72}}, color={0,0,127}));
  connect(IQMAX.y,variableLimiter. limit1) annotation (Line(points={{263,104},{256,
          104},{256,88},{262,88}}, color={0,0,127}));
  connect(QFlag.y,add6. u2) annotation (Line(points={{221,14},{228,14},{228,74}},
                     color={0,0,127}));
  connect(add7.y,product4. u2)
    annotation (Line(points={{75,-76},{96,-76}}, color={0,0,127}));
  connect(Vt_filt1.y,limiter4. u)
    annotation (Line(points={{-45,-90},{-28,-90}}, color={0,0,127}));
  connect(limiter4.y,division. u2) annotation (Line(points={{-5,-90},{2,-90},{2,
          -76},{12,-76}},
                     color={0,0,127}));
  connect(division.u1,limiter1. u) annotation (Line(points={{12,-64},{-170,-64},
          {-170,66},{-164,66}},
                            color={0,0,127}));
  connect(division.y,add7. u1)
    annotation (Line(points={{35,-70},{52,-70}}, color={0,0,127}));
  connect(integrator2.y,QFlag. u3) annotation (Line(points={{155,-70},{190,-70},
          {190,6},{198,6}}, color={0,0,127}));
  connect(add7.u2,QFlag. u3) annotation (Line(points={{52,-82},{42,-82},{42,-92},
          {190,-92},{190,6},{198,6}}, color={0,0,127}));
  connect(product4.y,integrator2. u)
    annotation (Line(points={{119,-70},{132,-70}}, color={0,0,127}));
  connect(frzState1.y, product4.u1) annotation (Line(points={{41,-6},{84,-6},{84,-64},{96,-64}},
        color={0,0,127}));
  connect(IPMIN.y,variableLimiter1. limit2) annotation (Line(points={{53,-200},{
          34,-200},{34,-178},{52,-178}}, color={0,0,127}));
  connect(IPMAX.y,variableLimiter1. limit1) annotation (Line(points={{53,-140},{
          34,-140},{34,-162},{52,-162}}, color={0,0,127}));
  connect(variableLimiter1.y, Ipcmd) annotation (Line(points={{75,-170},{254,-170},{254,-170},{310,-170}},
                                color={0,0,127}));
  connect(Vt, simpleLag.u)
    annotation (Line(points={{-320,160},{-288,160}}, color={0,0,127}));
  connect(limiter.y, add6.u1)
    annotation (Line(points={{-105,154},{228,154},{228,86}}, color={0,0,127}));
  connect(limiter5.y,division1. u2) annotation (Line(points={{-111,-210},{-86,-210},
          {-86,-176},{-74,-176}}, color={0,0,127}));
  connect(add8.y,limiter7. u)
    annotation (Line(points={{-255,-166},{-242,-166}},
                                                     color={0,0,127}));
  connect(integrator3.y,limiter8. u)
    annotation (Line(points={{-131,-166},{-114,-166}},
                                                     color={0,0,127}));
  connect(add8.u2,limiter8. u) annotation (Line(points={{-278,-172},{-278,-188},
          {-124,-188},{-124,-166},{-114,-166}}, color={0,0,127}));
  connect(limiter8.y,division1. u1) annotation (Line(points={{-91,-166},{-82,-166},
          {-82,-164},{-74,-164}}, color={0,0,127}));
  connect(Vt_filt3.y,limiter5. u)
    annotation (Line(points={{-177,-210},{-134,-210}},
                                                  color={0,0,127}));
  connect(add8.u1, Pref)
    annotation (Line(points={{-278,-160},{-320,-160}}, color={0,0,127}));
  connect(division1.y, variableLimiter1.u)
    annotation (Line(points={{-51,-170},{52,-170}}, color={0,0,127}));
  connect(variableLimiter.y, Iqcmd)
    annotation (Line(points={{285,80},{292,80},{292,170},{310,170}},
                                                 color={0,0,127}));
  connect(Pqflag_logic.y, ccl.Pqflag)
    annotation (Line(points={{241,-30},{258,-30}}, color={255,0,255}));
  connect(ccl.Iqcmd, Iqcmd) annotation (Line(points={{282,-25},{292,-25},{292,170},{310,170}},
                     color={0,0,127}));
  connect(ccl.Ipcmd, Ipcmd) annotation (Line(points={{282,-35},{292,-35},{292,-170},{310,-170}},
                      color={0,0,127}));
  connect(frzState2.y, product6.u1) annotation (Line(points={{-219,-130},{-204,-130},
          {-204,-160},{-192,-160}}, color={0,0,127}));
  connect(limiter7.y, product6.u2) annotation (Line(points={{-219,-166},{-212,-166},
          {-212,-172},{-192,-172}}, color={0,0,127}));
  connect(product6.y, integrator3.u)
    annotation (Line(points={{-169,-166},{-154,-166}}, color={0,0,127}));
  connect(VBIAS.y, add3.u1)
    annotation (Line(points={{-79,-36},{-60,-36}}, color={0,0,127}));
  connect(add3.u2, limiter1.u) annotation (Line(points={{-60,-48},{-170,-48},{
          -170,66},{-164,66}}, color={0,0,127}));
  connect(add3.y, VFlag.u3)
    annotation (Line(points={{-37,-42},{-4,-42},{-4,46}}, color={0,0,127}));
  annotation (Documentation(info="<html>
<p>
The REECB1 component used to represent the electrical controls of photovoltaic generation. The electrical controller actuates on the active and reactive power
reference from either the plant controller component or from power flow power reference values (in the case where there is no plant controller),
with feedback variables that original from the inverter interface component, specifically terminal voltage and generator power output,
and provides real (Ipcmd) and reactive current (Iqcmd) commands to the REGC types module.
</p>
<p>
For initialization purposes, there are 5 inputs that are derived from the inverter component: initial real and reactive injection currents (IP0 and IQ0), initial terminal voltage (v_0), and initial active and reactive power
injections (p_0 and q_0).
</p>
<p>
In terms of connectivity with other components to form the renewable source, the REECB1 component has five inputs, three of which are connected to the inverter component
(for instance REGCA1), and two more that can either be constant values from the power flow initialization or come from the connection to the plant controller.
The three REECB1 inputs that take in values from the output of the inverter model
are Vt, Pgen, and Qgen while the two inputs that could potentially be constant valued or come from the plant controller are Pref, and Qext.
</p>
<p>
The two PI controllers have non-windup limits, as in the block diagram of PSS&reg;E's REECB1: the reactive power PI
(<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses.PIwithNoVariableLimiter\">PIwithNoVariableLimiter</a>,
gains <code>Kqp</code> and <code>Kqi</code>) between <code>Vmin</code> and <code>Vmax</code>, and the voltage PI
(<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses.PIwithVariableLimiter\">PIwithVariableLimiter</a>,
gains <code>Kvp</code> and <code>Kvi</code>) between <code>Iqmin</code> and <code>Iqmax</code> of the current limit logic.
Both hold their integral states during a voltage dip.
</p>
<p>
With local voltage control (<code>vflag = false</code>, <code>qflag = true</code>, <code>pfflag = false</code>) the reference
of the voltage PI is <code>V0 + (Qext - q0)</code>, limited to <code>Vmin</code> and <code>Vmax</code>, where <code>V0</code>
is the initial terminal voltage and <code>q0</code> the initial reactive power. It starts at <code>V0</code> when
<code>Qext</code> starts at <code>q0</code> and <code>V0</code> lies within the limits, and a step of <code>Qext</code> by 0.02
raises it by 0.02 pu, as long as it stays within the limits. PSS&reg;E holds the same reference as one quantity,
which it starts at the initial voltage. The parameter <code>vref0</code> is the reference of the reactive current injection
(<code>Kqv</code>) only. With <code>pfflag = true</code> the reference is the reactive power of the power factor control without
an offset, limited to <code>Vmin</code> and <code>Vmax</code>. When this limited value differs from
<code>V0</code>, the voltage PI starts with an error: unless its gains are zero or a limit of the reactive current holds it
back, it moves the unit from its power flow, as in PSS&reg;E.
</p>
<p>
The injection <code>Iqinj</code> acts at all times, not only during a voltage dip. The initial values of the two reactive
current paths assume no injection: when <code>vref0</code> differs from the initial voltage by more than the dead band and
<code>Kqv</code> is not zero, the injection moves the unit from its power flow at the start, as in PSS&reg;E, unless a limit of the reactive
current holds it back. With
<code>vref0 = 0</code> the reference is the initial voltage, and there is no injection at the start.
</p>
<p>The modelling of such devices is based, mainly, on the following references:</p>
<ul>
<li>Siemens: \"PSS&reg;E Model Library\"
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[PSSE-MODELS]</a>,</li>
<li>WECC: \"Solar Photovoltaic Power Plant Modeling and Validation Guideline\"
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[WECCPhotovoltaic]</a>.</li>
</ul>
</html>"));
end REECB1;
