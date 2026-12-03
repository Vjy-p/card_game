export interface ServerCoinPackage {
  id: string;
  title: string;
  coins: number;
  amountInPaise: number;
  currency: "INR";
}

export const COIN_PACKAGES: Record<string, ServerCoinPackage> = {
  coins_500: {
    id: "coins_500",
    title: "Pocket Stash",
    coins: 500,
    amountInPaise: 8000,
    currency: "INR",
  },
  coins_1500: {
    id: "coins_1500",
    title: "Player Stack",
    coins: 1500,
    amountInPaise: 24000,
    currency: "INR",
  },
  coins_4000: {
    id: "coins_4000",
    title: "High Roller Vault",
    coins: 4000,
    amountInPaise: 59900,
    currency: "INR",
  },
  coins_10000: {
    id: "coins_10000",
    title: "Grand Casino Chest",
    coins: 10000,
    amountInPaise: 129900,
    currency: "INR",
  },
  coins_25000: {
    id: "coins_25000",
    title: "Champion Trove",
    coins: 25000,
    amountInPaise: 249900,
    currency: "INR",
  },
};

const UUID_REGEX =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

export function isValidUuid(value: string): boolean {
  return UUID_REGEX.test(value);
}
