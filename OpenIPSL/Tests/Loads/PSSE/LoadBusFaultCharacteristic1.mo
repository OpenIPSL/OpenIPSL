within OpenIPSL.Tests.Loads.PSSE;
model LoadBusFaultCharacteristic1 "Bolted fault at the load bus: characteristic 1, half constant power, half constant current"
  extends LoadBusFault(constantLoad(characteristic=1, a=Complex(0.5, 0.5), b=Complex(0, 0)));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p><a href=\"modelica://OpenIPSL.Tests.Loads.PSSE.LoadBusFault\">LoadBusFault</a> with the default <code>characteristic = 1</code>,
which is not the one of PSS&reg;E: one half of the load is constant power, the other half constant current.</p>
</html>"));
end LoadBusFaultCharacteristic1;
