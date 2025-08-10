module Tokens
  ( LabelRef (..)
  , LabelDef (..)
  , Token (..)
  ) where


data LabelRef = LabelName String
              | LabelForward String
              | LabelBackward String
              deriving (Show)

data LabelDef = LabelDef String
              deriving (Show)

data Token = Label LabelDef
           | Macro
           | Inst
           | Test LabelRef
           deriving (Show)
