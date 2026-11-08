KitDuffing : UGen {
    *ar { |freq = 138, strike = 0.65, decay = 0.42, hardness = 2.0|
        ^this.multiNew('audio', freq, strike, decay, hardness)
    }
}

KitWireContact : UGen {
    *ar { |head, gap = 0.085, wireFreq = 920|
        ^this.multiNew('audio', head, gap, wireFreq)
    }
    checkInputs { ^this.checkSameRateAsFirstInput }
}

KitKarmanPlate : UGen {
    *ar { |freq = 460, strike = 0.7, coupling = 18|
        ^this.multiNew('audio', freq, strike, coupling)
    }
}
