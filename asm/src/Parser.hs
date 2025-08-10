module Parser
  ( parseFile
  ) where

import Text.Parsec
import Text.Parsec.String (Parser)

import Lexer
import Tokens


p_LabelDef :: Parser LabelDef
p_LabelDef = LabelDef <$> labelDef

p_LabelName :: Parser LabelRef
p_LabelName = LabelName <$> labelName

p_LabelWithDir :: Parser LabelRef
p_LabelWithDir = go <$> labelWithDir
  where
    go (l, d) = LabelWithDir l d

p_line :: Parser [Token]
p_line = many1 (try label <|> test' <|> test) <* eol
  where
    label = TLabel <$> p_LabelDef
    test = TTest <$> p_LabelName
    test' = TTest <$> p_LabelWithDir
  

mainParser :: Parser [Token]
mainParser = whitespace *> (concat <$> many1 p_line) <* eof


parseFile :: String -> String -> Either ParseError [Token]
parseFile name contents = parse mainParser name contents
