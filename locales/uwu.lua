local Lang = {}

Lang.Info = {
    currency = '$',
    cash = 'Cash',
    bank = 'Bank',
}

Lang.DrawText = {
    success = 'Scanning for metals under you',
    fail = 'Cannot scan this material',
}

Lang.Fails = {
    inVehicle = 'You cannot use the metal detector in a vehicle!',
    alreadyDetecting = 'You are already using the metal detector!',
    broke = 'You do not have enough money!',
    noItems = 'You do not have any %s to sell',
    noFind = 'Nothing was found here. Try another spot!',
}

Lang.Success = {
    foundSomething = 'You found something!',
    sold = 'You sold %s items for ' .. Lang.Info.currency .. '%s',
}

Lang.Progress = {
    dig = 'Digging up your findings!',
}

Lang.Targets = {
    shops = {
        targ1 = {
            label = 'Buy Metal Detector for ' .. Lang.Info.currency .. '%s',
            icon = 'fas fa-shopping-basket',
            input = {
                header = 'Payment Type',
                title = 'Choose your payment method',
            }
        },
        targ2 = {
            label = 'Sell Items',
            icon = 'fas fa-shopping-basket',
            sellAll = 'Sell All',
            menuDescription = Lang.Info.currency .. '%s each',
            header = 'Metal Detector Sales'
        }
    }
}

return Lang
