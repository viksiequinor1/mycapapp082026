using {Currency} from '@sap/cds/common';


namespace vikas.common;

//My Own Data type
type Guid        : String(64);

// domain with fix values
type gender      : String(1) enum {
    male = 'M';
    female = 'F';
    undisclosed = 'U';
}

type PhoneNumber : String(30);
type Email       : String(250);
type AmountT     : Decimal(10, 2) @(Semantic.amount.currency: 'currency_code');

aspect amount {
    GROSS_AMOUNT : Decimal(15, 2) @(
        Semantic.amount.currency         : 'currency_code',
        title                            : '{i18n>GROSS_AMOUNT}'
    );
    NET_AMOUNT   : Decimal(15, 2) @(
        Semantic.amount.currency         : 'currency_code',
        title                            : '{i18n>NET_AMOUNT}'
    );
    TAX_AMOUNT   : Decimal(15, 2) @(
        Semantic.amount.currency         : 'currency_code',
        title                            : '{i18n>TAX_AMOUNT}'
    );
    CURRENCY     : Currency       @(title: '{i18n>CURRENCY_CODE}');
}