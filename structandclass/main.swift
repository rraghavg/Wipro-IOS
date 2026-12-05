import Foundation

struct Album{
    let title : String
    let artist : String
    let year : Int
    
    func printSummary(){
        print("\(title), (\(artist)), \(year).")
}


}

let red = Album(title: "Enchanted", artist:"Taylor Swift", year: 2020)
let wing = Album(title: "RocknRoll", artist: "ABBA", year: 2010)

print(red.title)
print(wing.year)

red.printSummary()
wing.printSummary()

struct Employee{
    let name : String
    var vacationremaining: Int
    
        mutating func takevacation(days:Int){
        if vacationremaining > days{
            vacationremaining -= days
            print("You can take vacation")
            print("days left\(vacationremaining)")
        }
        else{
            print("do not have enough vacations to take")
        }
    }
}

var archer = Employee(name: "James Archer", vacationremaining: 5)
archer.takevacation(days: 7)
print(archer.vacationremaining)
