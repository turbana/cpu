import Test.HUnit as H
import Text.Parsec (parse,eof)
import Text.Parsec.String (Parser)

import Lexer


main :: IO H.Counts
main = runTestTT $ basicTests

basicTests :: H.Test
basicTests = H.TestList $ map (makeTest numLit) numLitTests

makeTest :: (Eq a, Show a) => Parser a -> (String,a) -> H.Test
makeTest parser (src,expected) = H.TestLabel src $ H.TestCase $ do
    let gote = parse (whitespace *> parser <* eof) "" src
    case gote of
      Left e -> H.assertFailure $ show e
      Right got -> H.assertEqual src expected got

numLitTests :: [(String, Int)]
numLitTests =
  [("0b10", 2)
  ,("0o10", 8)
  ,("0d10", 10)
  ,("0x10", 16)]
