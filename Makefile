-include .env




deployOnSepolia :; forge script script/deployAirdrop.s.sol --rpc-url $(RPC_URL_SEPOLIA) --account $(sk_wallet) --broadcast --etherscan-api-key $(ETH_SEPOLIA_API) --verify
deployOnAnvil :; forge script script/deployAirdrop.s.sol --rpc-url $(anvil_rpc) --private-key $(anvil_key) --broadcast