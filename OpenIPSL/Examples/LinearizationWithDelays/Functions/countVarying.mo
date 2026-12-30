within OpenIPSL.Examples.LinearizationWithDelays.Functions;
function countVarying "Number of the states of a linear model that are not constant"
  extends Modelica.Icons.Function;
  input Real A[:, size(A, 1)] "State matrix";
  input Real B[size(A, 1), :] "Input matrix";
  output Integer n "Number of the states whose rows of A and B are not all zero";
algorithm
  n := 0;
  for i in 1:size(A, 1) loop
    if max(abs(A[i, :])) > 0 or (size(B, 2) > 0 and max(abs(B[i, :])) > 0) then
      n := n + 1;
    end if;
  end for;
  annotation (Documentation(info="<html>
<p>
The size of the result of
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.varyingStates\">varyingStates</a>.
</p>
</html>"));
end countVarying;
