module Lexer
  ( whitespace
  , numLit
  , regLit
  , cregLit
  ) where

import Control.Monad (void)
import Data.Char (ord, toLower, toUpper)
import Numeric (readBin, readOct, readDec, readHex)
import Text.Parsec
import Text.Parsec.String (Parser)

lexeme :: Parser a -> Parser a
lexeme p = p <* whitespace

whitespace :: Parser ()
whitespace = void $ many $ oneOf " \t\n"

symbol :: Char -> Parser ()
symbol c = lexeme $ symbol' c
symbol' :: Char -> Parser ()
symbol' c = void $ char c

literal :: String -> Parser ()
literal s = lexeme $ literal' s
literal' :: String -> Parser ()
literal' s = void $ string' s

-- tokens:
             -- reg
             -- spec_imm
             -- ireg
             -- creg
             -- cond
             -- number (bin,oct,dec,hex)
             -- expression
             -- label
             -- label ref
             -- macro
  

numLit :: Parser Int
numLit = choice (map gen config) <?> "number"
  where
    gen (reader,prefix,digits) = readNum <$> parseNum
      where
        readNum = fst . head . reader
        parseNum = lexeme $ prefix *> suffix
        suffix = many1 $ oneOf digits
    config =
      [(readBin, prefix 'b', "01")
      ,(readOct, prefix 'o', "01234567")
      ,(readHex, prefix 'x', "0123456789abcdefABCDEF")
      -- decimal has an optional prefix, so it needs to be last
      ,(readDec, (optional $ prefix 'd'), "0123456789")]
      where
        prefix c = try $ symbol' '0' *> (symbol' low <|> symbol' up)
          where
            low = toLower c
            up = toUpper c

regLit :: Parser Int
regLit = (readNumChar <$> register) <?> "register"
  where
    register = lexeme $ symbol' '$' *> oneOf "01234567"

cregLit :: Parser Int
cregLit = (readNumChar <$> register) <?> "control register"
  where
    register = lexeme $ literal' "$cr" *> oneOf "0123"


readNumChar :: Char -> Int
readNumChar = (subtract $ ord '0') . ord
