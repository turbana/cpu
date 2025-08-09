import Test.HUnit as H
import Text.Parsec (parse,eof)
import Text.Parsec.String (Parser)

import Lexer


main :: IO ()
main = H.runTestTTAndExit $ basicTests

basicTests :: H.Test
basicTests = H.TestList $
             map (makeTest numLit) numLitTests
             ++ map (makeTest regLit) regLitTests
             ++ map (makeTest cregLit) cregLitTests
             ++ map (makeTest labelDef) labelDefTests
             ++ map (makeTest labelWithDir) labelWithDirTests

makeTest :: (Eq a, Show a) => Parser a -> (String,a) -> H.Test
makeTest parser (src,expected) = H.TestLabel src $ H.TestCase $ do
    let gote = parse (whitespace *> parser <* eof) "" src
    case gote of
      Left e -> H.assertFailure $ show e
      Right got -> H.assertEqual src expected got

numLitTests :: [(String, Int)]
numLitTests =
  [("0b0", 0)
  ,("0o0", 0)
  ,("0d0", 0)
  ,("0x0", 0)
  ,("0b1", 1)
  ,("0o1", 1)
  ,("0d1", 1)
  ,("0x1", 1)
  ,("0b10", 2)
  ,("0o10", 8)
  ,("0d10", 10)
  ,("0x10", 16)
  ,("0B11", 3)
  ,("0O11", 9)
  ,("0D11", 11)
  ,("0X11", 17)
  ,("0b1010101010", 682)
  ,("0o7654321076", 1051828798)
  ,("0d9876543210", 9876543210)
  ,("0xfedcba9876", 1094624909430)
  ,("42", 42)
  ,("0XDeaDBeeF", 0xdeadbeef)
  ]

regLitTests :: [(String, Int)]
regLitTests =
  [("$0", 0)
  ,("$1", 1)
  ,("$2", 2)
  ,("$3", 3)
  ,("$4", 4)
  ,("$5", 5)
  ,("$6", 6)
  ,("$7", 7)]

cregLitTests :: [(String, Int)]
cregLitTests =
  [("$cr0", 0)
  ,("$cr1", 1)
  ,("$cr2", 2)
  ,("$cr3", 3)]

labelDefTests :: [(String, String)]
labelDefTests =
  [("foo:", "foo")
  ,("1:", "1")
  ,("bar_asdf:", "bar_asdf")
  ,("_@:", "_@")]

labelWithDirTests :: [(String, (Int, Char))]
labelWithDirTests =
  [("1f", (1, 'f'))
  ,("42b", (42, 'b'))]
