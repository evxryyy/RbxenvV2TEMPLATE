declare namespace Addresses {
    const ROOT_ADDRESS = 0x0A00
    const BASE_ADDRESS = 0x1A00
    
    function toAddress(index: number) : string
    function toIndex(address: string) : number
}

export = Addresses