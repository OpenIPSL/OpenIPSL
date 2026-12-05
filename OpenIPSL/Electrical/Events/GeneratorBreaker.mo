within OpenIPSL.Electrical.Events;
model GeneratorBreaker "Generator circuit breaker supporting synchronous machines and current-source inverters"
  parameter Boolean isCurrentSource = false
    "= true for current-injection generators (e.g., REGCA1/BESS); = false for synchronous machines"
    annotation (Evaluate=true, choices(checkBox=true));
  parameter Boolean enableTrigger = false
    "= true to control breaker via external Boolean Trigger input"
    annotation (Evaluate=true, choices(checkBox=true));
  parameter OpenIPSL.Types.Time t_o = Modelica.Constants.inf
    "Opening time when enableTrigger = false"
    annotation (Dialog(enable=not enableTrigger));
  parameter Boolean rc_enabled = false
    "Enable reclosure when enableTrigger = false"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(enable=not enableTrigger));
  parameter OpenIPSL.Types.Time t_rc = Modelica.Constants.inf
    "Reclosing time when rc_enabled = true"
    annotation (Dialog(enable=not enableTrigger and rc_enabled));
  parameter OpenIPSL.Types.PerUnit vIsolated = 1.0
    "Isolated terminal voltage magnitude on current-source generator side when open"
    annotation (Dialog(enable=isCurrentSource));

  OpenIPSL.Interfaces.PwPin gen "Generator-side electrical terminal"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}}),
        iconTransformation(extent={{-110,-10},{-90,10}})));
  OpenIPSL.Interfaces.PwPin bus "Network bus-side electrical terminal"
    annotation (Placement(transformation(extent={{90,-10},{110,10}}),
        iconTransformation(extent={{90,-10},{110,10}})));
  Modelica.Blocks.Interfaces.BooleanInput Trigger if enableTrigger
    "External trip trigger signal (true = open breaker)"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}},
        rotation=270, origin={0,120}),
        iconTransformation(extent={{-20,-20},{20,20}},
        rotation=270, origin={0,120})));

  Boolean open "True when breaker is open and generator is disconnected";
  OpenIPSL.Types.PerUnit P_bus
    "Active power delivered to network bus (pu on system base)";
  OpenIPSL.Types.PerUnit Q_bus
    "Reactive power delivered to network bus (pu on system base)";

protected
  Modelica.Blocks.Interfaces.BooleanOutput openInternal
    "Internal Boolean breaker status";

equation
  if not enableTrigger then
    if not rc_enabled and time >= t_o then
      openInternal = true;
    elseif rc_enabled and time >= t_o and time < t_rc then
      openInternal = true;
    else
      openInternal = false;
    end if;
  end if;

  connect(Trigger, openInternal);
  open = openInternal;

  if open then
    bus.ir = 0.0;
    bus.ii = 0.0;
    if isCurrentSource then
      gen.vr = vIsolated;
      gen.vi = 0.0;
    else
      gen.ir = 0.0;
      gen.ii = 0.0;
    end if;
  else
    gen.vr = bus.vr;
    gen.vi = bus.vi;
    bus.ir = -gen.ir;
    bus.ii = -gen.ii;
  end if;

  P_bus = -(bus.vr*bus.ir + bus.vi*bus.ii);
  Q_bus = -(bus.vi*bus.ir - bus.vr*bus.ii);

  annotation (
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}), graphics={
      Ellipse(
        extent={{-100,100},{100,-100}},
        lineColor={28,108,200},
        fillColor={255,255,255},
        fillPattern=FillPattern.Solid),
      Line(points={{-90,0},{-40,0}}, color={0,0,255}),
      Ellipse(extent={{-44,4},{-36,-4}}, lineColor={0,0,255}),
      Line(points={{-37,2},{38,40}}, color={0,0,255}),
      Line(points={{40,0},{90,0}}, color={0,0,255}),
      Line(points={{40,20},{40,0}}, color={0,0,255}),
      Text(
        extent={{-80,-30},{80,-70}},
        textColor={28,108,200},
        textString="GEN CB"),
      Text(
        extent={{-150,150},{150,110}},
        textColor={64,64,64},
        textString="%name")}),
    Documentation(info="<html>
<p>Series circuit breaker placed between a generator terminal (<code>gen</code>) and its network bus (<code>bus</code>). When <code>open = true</code>, the network side draws identically zero current (<code>bus.ir = 0</code>, <code>bus.ii = 0</code>), disconnecting the generator from the grid.</p>
<p>Set <code>isCurrentSource = false</code> (default) for voltage-source synchronous machines (<code>GENCLS</code>, <code>GENROU</code>, <code>GENTPJ</code>), where the isolated generator side is left open-circuit (<code>gen.ir = 0</code>, <code>gen.ii = 0</code>). Set <code>isCurrentSource = true</code> for current-injection renewable/inverter models (<code>REGCA1</code>, <code>BESS</code>, <code>WT4G</code>), where the isolated generator pin is terminated into a nominal voltage sink (<code>gen.vr = vIsolated</code>, <code>gen.vi = 0</code>) to avoid an overdetermined series current-source singularity.</p>
<p>See also <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a> and <a href=\"modelica://OpenIPSL.Electrical.Events.Breaker\">Breaker</a>.</p>
</html>"));
end GeneratorBreaker;
