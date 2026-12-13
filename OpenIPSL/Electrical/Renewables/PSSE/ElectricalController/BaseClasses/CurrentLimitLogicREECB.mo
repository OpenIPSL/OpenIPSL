within OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses;
model CurrentLimitLogicREECB "Current Limit Logic for REECB"

  parameter OpenIPSL.Types.PerUnit start_ii "Starting current value from Iqcmd (comes from power flow simulation)";
  parameter OpenIPSL.Types.PerUnit start_ir "Starting current value from Ipcmd (comes from power flow simulation)";
  parameter OpenIPSL.Types.PerUnit Imax "Maximum limit on total converter current";

  Modelica.Blocks.Interfaces.RealInput Iqcmd annotation (Placement(transformation(extent={{140,30},{100,70}})));
  Modelica.Blocks.Interfaces.RealInput Ipcmd annotation (Placement(transformation( extent={{140,-70},{100,-30}})));
  Modelica.Blocks.Interfaces.RealOutput Iqmin annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-60,110})));
  Modelica.Blocks.Interfaces.RealOutput Iqmax annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={60,110})));
  Modelica.Blocks.Interfaces.RealOutput Ipmin annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={-60,-110})));
  Modelica.Blocks.Interfaces.RealOutput Ipmax annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={60,-110})));
  Modelica.Blocks.Interfaces.BooleanInput Pqflag "Priority to reactive current (false) or active current (true)." annotation (Placement(transformation(extent={{-140,-20},{-100,20}})));

  OpenIPSL.Types.PerUnit Ipre "Square of the current left by the priority axis: Imax^2 - Iqcmd^2 (Q priority) or Imax^2 - Ipcmd^2 (P priority)";
  OpenIPSL.Types.PerUnit Ipost "Current left for the other axis, sqrt(Ipre), zero when Ipre is negative";

equation

  Ipre = if Pqflag == true then Imax^2 - Ipcmd^2 else Imax^2 - Iqcmd^2;
  Ipost = noEvent(if Ipre > 0 then sqrt(Ipre) else 0) "Ipre is zero when the priority command is at Imax: noEvent keeps a solver iterate below zero out of sqrt";
  Ipmax = if Pqflag == true then Imax else Ipost;
  Ipmin = 0;
  Iqmax = if Pqflag == true then Ipost else Imax;
  Iqmin = -Iqmax;

  annotation (Icon(graphics={
          Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={28,108,200}), Text(
          extent={{-60,40},{60,-40}},
          textColor={28,108,200},
          textString="CLL REECB"), Text(
          extent={{-80,106},{-40,66}},
          textColor={28,108,200},
          textString="IQMIN"), Text(
          extent={{40,106},{80,66}},
          textColor={28,108,200},
          textString="IQMAX"), Text(
          extent={{-78,-68},{-38,-108}},
          textColor={28,108,200},
          textString="IPMIN"), Text(
          extent={{40,-68},{80,-108}},
          textColor={28,108,200},
          textString="IPMAX"), Text(
          extent={{52,70},{92,30}},
          textColor={28,108,200},
          textString="IQCMD"), Text(
          extent={{50,-30},{90,-70}},
          textColor={28,108,200},
          textString="IPCMD")}),
    Documentation(info="<html>
The pseudo-code for the current limit logic in the REECB electrical controller detailed below. Ipre is exactly zero
whenever the priority command is at Imax; <code>noEvent</code> keeps a solver iterate just below zero out of
<code>sqrt</code>.
<pre>
<code>
if Pqflag = true:
   Ipre = Imax^2 - Ipcmd^2;
else:
   Ipre = Imax^2 - Iqcmd^2;

Ipost = noEvent(if Ipre &gt; 0 then sqrt(Ipre) else 0);

if Pqflag = true:
   Ipmax = Imax;
   Ipmin = 0;
   Iqmax = Ipost;
   Iqmin = -Iqmax;
end

if Pqflag = false:
   Ipmax = Ipost;
   Ipmin = 0;
   Iqmax = Imax;
   Iqmin = -Iqmax;
end
</code>
</pre>
<p>The modelling of the current limit logic for the REECB electrical controller is based on the following references:</p>
<ul>
<li>Siemens: \"PSS&reg;E Model Library\"
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[PSSE-MODELS]</a>,</li>
<li>WECC: \"Solar Photovoltaic Power Plant Modeling and Validation Guideline\"
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[WECCPhotovoltaic]</a>.</li>
</ul>
</html>"));
end CurrentLimitLogicREECB;
