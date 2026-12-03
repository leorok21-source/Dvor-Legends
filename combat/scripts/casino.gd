extends RefCounted
var data
var rng:=RandomNumberGenerator.new()
const BETS:Array=[10,20,50,100]
const SYMBOLS:Array=["7","BAR","КОЛОКОЛ","ВИШНЯ","ЛИМОН"]
const PAYS:Array=[159,39,19,9,5]
func _init(owner_data) -> void:
 data=owner_data
 rng.randomize()
func active() -> bool:return data.casino_state.get("phase","") in ["spin","play","hold"]
func select_game(game:String) -> String:
 if game not in ["slots","blackjack","poker"]:return "Неизвестная игра"
 if data.casino_state.get("game","")==game:return ""
 if active():return "Сначала заверши начатую партию"
 data.casino_state={"game":game,"phase":"ready"}
 data.save_game()
 return ""
func can_bet(bet:int) -> bool:return bet in BETS and data.coins>=bet and not active()
func weighted_symbol() -> int:
 var n:=rng.randi_range(1,15)
 var acc:=0
 for i in 5:
  acc+=i+1
  if n<=acc:return i
 return 4
func slot_payout(reels:Array,bet:int) -> int:
 if reels[0]==reels[1] and reels[1]==reels[2]:return bet*int(PAYS[int(reels[0])])
 if reels.count(3)==2:return bet*5
 return 0
func spin(bet:int) -> String:
 if not can_bet(bet):return "Не хватает тугриков или партия ещё идёт"
 var reels:Array=[weighted_symbol(),weighted_symbol(),weighted_symbol()]
 data.coins-=bet
 data.casino_state={"game":"slots","phase":"spin","bet":bet,"reels":reels,"payout":slot_payout(reels,bet)}
 data.save_game()
 return ""
func finish_spin() -> void:
 if data.casino_state.get("game","")!="slots" or data.casino_state.get("phase","")!="spin":return
 data.coins+=int(data.casino_state.payout)
 data.casino_state.phase="done"
 data.save_game()
func deck() -> Array:
 var cards:Array=range(52)
 for i in range(51,0,-1):
  var j:=rng.randi_range(0,i)
  var temp=cards[i]
  cards[i]=cards[j]
  cards[j]=temp
 return cards
func take(state:Dictionary) -> int:
 var card:int=int(state.deck[int(state.next)])
 state.next=int(state.next)+1
 return card
static func rank(card:int) -> int:return card%13+1
static func suit(card:int) -> int:return card/13
static func value(cards:Array) -> int:
 var total:=0
 var aces:=0
 for card in cards:
  var rank_:int=rank(int(card))
  total+=mini(10,rank_)
  if rank_==1:aces+=1
 if aces>0 and total+10<=21:total+=10
 return total
func blackjack_deal(bet:int) -> String:
 if not can_bet(bet):return "Не хватает тугриков или партия ещё идёт"
 data.coins-=bet
 var state:Dictionary={"game":"blackjack","phase":"play","bet":bet,"deck":deck(),"next":0,"player":[],"dealer":[]}
 for i in 2:
  state.player.append(take(state))
  state.dealer.append(take(state))
 data.casino_state=state
 if value(state.player)==21 or value(state.dealer)==21:settle_blackjack()
 else:data.save_game()
 return ""
func hit() -> void:
 var state:Dictionary=data.casino_state
 if state.get("game","")!="blackjack" or state.get("phase","")!="play":return
 state.player.append(take(state))
 if value(state.player)>=21:stand()
 else:data.save_game()
func stand() -> void:
 var state:Dictionary=data.casino_state
 if state.get("game","")!="blackjack" or state.get("phase","")!="play":return
 if value(state.player)<=21:
  while value(state.dealer)<17:state.dealer.append(take(state))
 settle_blackjack()
func double_down() -> void:
 var state:Dictionary=data.casino_state
 if state.get("game","")!="blackjack" or state.get("phase","")!="play" or state.player.size()!=2 or data.coins<int(state.bet):return
 data.coins-=int(state.bet)
 state.bet=int(state.bet)*2
 state.doubled=true
 state.player.append(take(state))
 stand()
func settle_blackjack() -> void:
 var state:Dictionary=data.casino_state
 if state.get("phase","")!="play":return
 var p:=value(state.player)
 var d:=value(state.dealer)
 var natural:bool=p==21 and state.player.size()==2 and not state.get("doubled",false)
 var dealer_natural:bool=d==21 and state.dealer.size()==2
 var payout:=0
 var title:="ПРОИГРЫШ"
 if p>21:title="ПЕРЕБОР"
 elif natural and not dealer_natural:
  payout=int(state.bet)*4
  title="БЛЭКДЖЕК!"
 elif dealer_natural and not natural:title="БЛЭКДЖЕК У ДИЛЕРА"
 elif p==d:
  payout=int(state.bet)
  title="НИЧЬЯ · ВОЗВРАТ СТАВКИ"
 elif d>21 or p>d:
  payout=int(state.bet)*3
  title="ПОБЕДА"
 state.payout=payout
 state.message=title
 state.phase="done"
 data.coins+=payout
 data.save_game()
func poker_deal(bet:int) -> String:
 if not can_bet(bet):return "Не хватает тугриков или партия ещё идёт"
 data.coins-=bet
 var state:Dictionary={"game":"poker","phase":"hold","bet":bet,"deck":deck(),"next":0,"cards":[],"held":[false,false,false,false,false]}
 for i in 5:state.cards.append(take(state))
 data.casino_state=state
 data.save_game()
 return ""
func hold(index:int) -> void:
 var state:Dictionary=data.casino_state
 if state.get("game","")!="poker" or state.get("phase","")!="hold" or index<0 or index>=5:return
 state.held[index]=not state.held[index]
 data.save_game()
static func poker_rank(cards:Array) -> Dictionary:
 var ranks:Array=[]
 var counts:Dictionary={}
 var flush:=true
 for card in cards:
  var rank_:int=rank(int(card))
  if rank_==1:rank_=14
  ranks.append(rank_)
  counts[rank_]=int(counts.get(rank_,0))+1
  if suit(int(card))!=suit(int(cards[0])):flush=false
 ranks.sort()
 var straight:bool=counts.size()==5 and (int(ranks[4])-int(ranks[0])==4 or ranks==[2,3,4,5,14])
 var groups:Array=counts.values()
 groups.sort()
 if straight and flush and ranks==[10,11,12,13,14]:return {"name":"РОЯЛ-ФЛЕШ","multiplier":499}
 if straight and flush:return {"name":"СТРИТ-ФЛЕШ","multiplier":99}
 if 4 in groups:return {"name":"КАРЕ","multiplier":49}
 if groups==[2,3]:return {"name":"ФУЛЛ-ХАУС","multiplier":17}
 if flush:return {"name":"ФЛЕШ","multiplier":11}
 if straight:return {"name":"СТРИТ","multiplier":7}
 if 3 in groups:return {"name":"ТРОЙКА","multiplier":5}
 if groups.count(2)==2:return {"name":"ДВЕ ПАРЫ","multiplier":3}
 for rank_ in counts:
  if int(counts[rank_])==2:return {"name":"ПАРА","multiplier":1}
 return {"name":"НЕТ КОМБИНАЦИИ","multiplier":0}
func poker_draw() -> void:
 var state:Dictionary=data.casino_state
 if state.get("game","")!="poker" or state.get("phase","")!="hold":return
 for i in 5:
  if not state.held[i]:state.cards[i]=take(state)
 var result:=poker_rank(state.cards)
 state.message=result.name
 state.payout=int(state.bet)*int(result.multiplier)
 state.phase="done"
 data.coins+=int(state.payout)
 data.save_game()
