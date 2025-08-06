module Lib
    ( mainParser
    ) where

import Control.Monad (void)
import Numeric (readBin, readOct, readDec, readHex)
import Text.Parsec
import Text.Parsec.String (Parser)


-- Lexing
lexeme :: Parser a -> Parser a
lexeme p = p <* whitespace

whitespace :: Parser ()
whitespace = void $ many $ oneOf " \t\n"

symbol :: Char -> Parser ()
symbol c = void $ lexeme $ char c

literal :: [Char] -> Parser ()
literal s = void $ lexeme $ string s

-- tokens:
             -- reg
             -- spec_imm
             -- ireg
             -- creg
             -- cond
             -- number (bin,oct,dec,hex)
             -- expression
             -- label
             -- label def
             -- macro

regPrefix = char '$'
cregPrefix = string "$cr"
  
regDigit = oneOf "01234567"
cregDigit = oneOf "0123"

comma = symbol ','
commentSymbol = symbol ';'
-- numberSign = oneOf "-+"

-- prefixBin = string "0b"
-- prefixBin = char 'b'
-- prefixHex = string "0x"

-- digitBin = oneOf "01"

-- numBin :: Parser Int
-- numBin = lexeme ((:) <$> prefixBin <*> many1 digitBin)

-- numBin = lexeme ((:) <$> prefix <*> many1 digit)
-- numBin :: Parser Int
-- numBin = parseStr <$> lexeme ((++) <$> prefix *> many1 digit)
--   where
--     parseStr = fst . head . readBin
--     prefix = string "0b"
--     digit = oneOf "01"


-- numParser :: Int -> Parser Int
-- numParser 2 = numParser' readBin (string "0b") (many1 $ oneOf "01")
-- numParser 8 = numParser' readOct (string "0o") (many1 $ oneOf "01234567")


-- numBin = numParser 8


-- numParser' :: (Eq a, Num a) ReadS a => Parser [Char] -> Parser[Char] -> Parser Int
numParser reader prefix suffix = toint <$> parseNum
  where
    parseNum = lexeme ((++) <$> prefix *> suffix)
    toint = fst . head . reader

numBin = numParser readBin (string "0b") (many1 $ oneOf "01")
numOct = numParser readOct (string "0o") (many1 $ oneOf "0123456")
numDec = numParser readDec (string "0d") (many1 $ oneOf "0123456789")
numHex = numParser readHex (string "0x") (many1 $ oneOf "0123456789abcdef")
num = try numBin <|> try numOct <|> try numDec <|> try numHex <?> "number"

-- num = choice [try numBin, try numOct, numDec, numHex]


register = lexeme (regPrefix *> regDigit) <?> "register"
controlRegister = lexeme (cregPrefix *> cregDigit) <?> "control register"







-- register :: Parser Char
registerRegular = lexeme (r *> num <?> "foobaz")
  where
    r = char '$' <?> "baz"
    num = oneOf "01234567" <?> "register"

registerControl = lexeme (cr *> num <?> "foo")
  where
    cr = string "$cr" <?> "bar"
    num = oneOf "0123" <?> "control register"

-- mainParser = try registerRegular <|> registerControl
-- mainParser = try register <|> controlRegister
mainParser = num
