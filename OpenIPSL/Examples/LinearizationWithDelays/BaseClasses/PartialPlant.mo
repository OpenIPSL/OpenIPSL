within OpenIPSL.Examples.LinearizationWithDelays.BaseClasses;
partial model PartialPlant "SMIB system with a GENROU machine and a GGOV1 governor, with one input and three outputs for linearization"
  extends OpenIPSL.Tests.BaseClasses.SMIB(pwFault(t1=tFault, t2=tFault + 0.15));
  parameter OpenIPSL.Types.DelayType delay=OpenIPSL.Types.DelayType.FixedDelay
    "Model of the transport lag Teng of the governor's turbine";
  parameter Types.Time tFault=1000 "Start of the three-phase fault of the base class (after the end of the simulation by default)";
  OpenIPSL.Electrical.Machines.PSSE.GENROU gENROU(
    Xppd=0.2,
    Xppq=0.2,
    Xpp=0.2,
    Xl=0.12,
    Tpd0=5,
    Tppd0=0.50000E-01,
    Tppq0=0.1,
    H=4.0000,
    D=0,
    Xd=1.41,
    Xq=1.3500,
    Xpd=0.3,
    S10=0.1,
    S12=0.5,
    Xpq=0.6,
    Tpq0=0.7,
    angle_0=0.0706207995986839,
    M_b=100000000,
    P_0=40000000,
    Q_0=5416582,
    v_0=1) annotation (Placement(transformation(extent={{-88,-20},{-48,20}})));
  OpenIPSL.Electrical.Controls.PSSE.TG.GGOV1 gGOV1(
    delay=delay,
    R=0.,
    T_pelec=1,
    maxerr=0.05,
    minerr=-0.05,
    Kpgov=10,
    Kigov=2,
    Kdgov=0,
    Tdgov=1,
    Vmax=1,
    Vmin=0.15,
    Tact=0.5,
    Kturb=1.5,
    Wfnl=0.2,
    Tb=0.1,
    Tc=0,
    Teng=0.5,
    Tfload=3,
    Kpload=2,
    Kiload=0.67,
    Ldref=1,
    Dm=0,
    Ropen=0.1,
    Rclose=-0.1,
    Kimw=0,
    Aset=0.1,
    Ka=10,
    Ta=0.1,
    Trate=0,
    db=0,
    Tsa=4,
    Tsb=5,
    Rup=99,
    Rdown=-99,
    DELT=0.0001,
    Flag=0,
    Rselect=0) annotation (Placement(transformation(extent={{-60,60},{-80,40}})));
  OpenIPSL.Electrical.Loads.PSSE.Load_ExtInput loadInput(
    P_0=0,
    Q_0=0,
    v_0=constantLoad.v_0,
    angle_0=constantLoad.angle_0,
    d_P=0,
    t1=0,
    d_t=0) "Load without power in the power flow; its input adds active power (pu, system base)"
    annotation (Placement(transformation(extent={{-40,-72},{-20,-52}})));
  Modelica.Blocks.Interfaces.RealInput dP "Active power drawn by the load at bus LOAD (pu, system base)"
    annotation (Placement(transformation(extent={{-180,-20},{-140,20}}),
        iconTransformation(extent={{-180,-20},{-140,20}})));
  Modelica.Blocks.Interfaces.RealOutput SPEED "Machine speed deviation from nominal (pu)"
    annotation (Placement(transformation(extent={{140,70},{160,90}}),
        iconTransformation(extent={{140,70},{160,90}})));
  Modelica.Blocks.Interfaces.RealOutput PMECH "Turbine mechanical power (pu, machine base)"
    annotation (Placement(transformation(extent={{140,-10},{160,10}}),
        iconTransformation(extent={{140,-10},{160,10}})));
  Modelica.Blocks.Interfaces.RealOutput PELEC "Machine electrical power (pu, machine base)"
    annotation (Placement(transformation(extent={{140,-90},{160,-70}}),
        iconTransformation(extent={{140,-90},{160,-70}})));
  Modelica.Blocks.Sources.RealExpression sPEED_out(y=gENROU.SPEED)
    annotation (Placement(transformation(extent={{100,70},{120,90}})));
  Modelica.Blocks.Sources.RealExpression pMECH_out(y=gENROU.PMECH)
    annotation (Placement(transformation(extent={{110,-10},{130,10}})));
  Modelica.Blocks.Sources.RealExpression pELEC_out(y=gENROU.PELEC)
    annotation (Placement(transformation(extent={{100,-90},{120,-70}})));
equation
  connect(gGOV1.PELEC, gENROU.PELEC) annotation (Line(points={{-62,56},{-36,56},{-36,6},{-46,6}}, color={0,0,127}));
  connect(gENROU.EFD0, gENROU.EFD) annotation (Line(points={{-46,-10},{-40,-10},{-40,-26},{-98,-26},{-98,-12},{-92,-12}}, color={0,0,127}));
  connect(gGOV1.PMECH, gENROU.PMECH) annotation (Line(points={{-81,50},{-98,50},{-98,12},{-92,12}}, color={0,0,127}));
  connect(gENROU.SPEED, gGOV1.SPEED) annotation (Line(points={{-46,14},{-40,14},{-40,44},{-62,44}}, color={0,0,127}));
  connect(gENROU.p, GEN1.p) annotation (Line(points={{-48,0},{-30,0}}, color={0,0,255}));
  connect(loadInput.p, LOAD.p) annotation (Line(points={{-30,-52},{-30,-40},{0,-40},{0,0}}, color={0,0,255}));
  connect(dP, loadInput.u) annotation (Line(points={{-160,0},{-120,0},{-120,
          -56.5},{-38.1,-56.5}},                                                                   color={0,0,127}));
  connect(sPEED_out.y, SPEED)
    annotation (Line(points={{121,80},{150,80}}, color={0,0,127}));
  connect(pMECH_out.y, PMECH)
    annotation (Line(points={{131,0},{150,0}}, color={0,0,127}));
  connect(pELEC_out.y, PELEC)
    annotation (Line(points={{121,-80},{150,-80}}, color={0,0,127}));
  annotation (Documentation(info="<html>
<p>
The system of the test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">Tests.Controls.PSSE.TG.GGOV1</a>,
a GENROU machine with a GGOV1 governor (transport lag <code>Teng = 0.5</code> s) on the single machine infinite bus
system <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">Tests.BaseClasses.SMIB</a>, with:
</p>
<ul>
<li>one input, <code>dP</code>: the active power of a load at bus LOAD that draws no power in the power flow
(<a href=\"modelica://OpenIPSL.Electrical.Loads.PSSE.Load_ExtInput\">Load_ExtInput</a> with <code>P_0 = Q_0 = 0</code>),
so that the input does not change the operating point;</li>
<li>three outputs: the machine's speed deviation <code>SPEED</code>, the mechanical power <code>PMECH</code> and the
electrical power <code>PELEC</code>;</li>
<li>the parameter <code>delay</code>, passed to the governor, which chooses the model of the transport lag;</li>
<li>the fault of the base class moved to <code>tFault = 1000</code> s, after the end of every simulation of this package.</li>
</ul>
<p>
A model with top-level inputs and outputs is what the linearization functions of the Modelica tools need: the linear
model has the matrices <code>A</code>, <code>B</code>, <code>C</code>, <code>D</code> between these signals.
</p>
</html>"),
    Icon(coordinateSystem(extent={{-140,-140},{140,140}}, grid={2,2}), graphics
        ={Ellipse(
          extent={{-140,140},{140,-140}},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineThickness=1,
          pattern=LinePattern.None),
        Text(
          extent={{-240,78},{-140,20}},
          textColor={0,0,255},
          horizontalAlignment=TextAlignment.Right,
          textString="dPLoad",
          fontName="Geist Mono"),
        Text(
          extent={{140,140},{222,78}},
          textColor={0,0,255},
          horizontalAlignment=TextAlignment.Left,
          fontName="Geist Mono",
          textString="Speed"),
        Text(
          extent={{140,60},{222,0}},
          textColor={0,0,255},
          horizontalAlignment=TextAlignment.Left,
          textString="Pmech",
          fontName="Geist Mono"),
        Text(
          extent={{140,-20},{220,-80}},
          textColor={0,0,255},
          horizontalAlignment=TextAlignment.Left,
          textString="Pelec",
          fontName="Geist Mono")}),
    Diagram(coordinateSystem(extent={{-140,-140},{140,140}}, grid={2,2})));
end PartialPlant;
